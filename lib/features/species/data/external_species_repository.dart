import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
import 'package:csv/csv.dart';

import '../../../core/sync/sync_exceptions.dart';
import '../../../core/utils/string_utils.dart';

part 'external_species_repository.g.dart';

class ExternalSpecies {
  final String popularName;
  final String scientificName;

  ExternalSpecies({required this.popularName, required this.scientificName});
}

@riverpod
class ExternalSpeciesRepository extends _$ExternalSpeciesRepository {
  Database? _db;
  static const _lastUpdateKey = 'flora_brasil_last_update';
  static const _defaultDate = '2026-05-01'; // Data do arquivo original

  @override
  Future<void> build() async {
    ref.onDispose(() {
      _db?.close();
      _db = null;
    });

    if (_db != null) return;

    final dbFile = await _getDatabaseFile();
    
    // O arquivo de 12KB (12288 bytes) é um banco SQLite vazio.
    // O real deve ter cerca de 11MB.
    bool shouldCopy = !await dbFile.exists() || await dbFile.length() < 1000000; // Menos de 1MB
    
    if (shouldCopy) {
      await _copyFromAssets(dbFile);
    }

    try {
      _db = sqlite3.open(dbFile.path);
      
      final countResult = _db!.select('SELECT COUNT(*) as cnt FROM external_species');
      final int count = countResult.first['cnt'] as int;

      if (count == 0) {
        _db!.close();
        await _copyFromAssets(dbFile);
        _db = sqlite3.open(dbFile.path);
      }
    } catch (e) {
      // Failed to open or verify DB
    }
  }

  Future<void> _copyFromAssets(File dbFile) async {
    try {
      final data = await rootBundle.load('assets/data/flora_brasil.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await dbFile.writeAsBytes(bytes, flush: true);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastUpdateKey, _defaultDate);
    } catch (e) {
      // Error copying DB
    }
  }

  Future<int> getSpeciesCount() async {
    await future;
    if (_db == null) return 0;
    try {
      final count = _db!.select('SELECT COUNT(*) as cnt FROM external_species');
      return count.first['cnt'] as int;
    } catch (e) {
      return 0;
    }
  }

  Future<String> getLastUpdateDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUpdateKey) ?? _defaultDate;
  }

  Future<File> _getDatabaseFile() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return File(join(docsDir.path, 'external_flora.db'));
  }

  /// Up to [_searchLimit] species whose popular or scientific name contains
  /// [query], ignoring case, accents and hyphens; names starting with it
  /// come first.
  Future<List<ExternalSpecies>> search(String query) async {
    await future;
    final key = query.searchKey();
    if (_db == null || key.isEmpty) return [];

    try {
      _ensureSearchIndex();
      final results = _db!.select(
        'SELECT s.popular_name, s.scientific_name '
        'FROM temp.species_search k '
        'JOIN external_species s ON s.rowid = k.id '
        'WHERE instr(k.popular, ?1) > 0 OR instr(k.scientific, ?1) > 0 '
        'ORDER BY instr(k.popular, ?1) <> 1 AND instr(k.scientific, ?1) <> 1, '
        'length(k.popular), k.id '
        'LIMIT $_searchLimit',
        [key],
      );

      return results.map((row) {
        return ExternalSpecies(
          popularName: row['popular_name'] as String,
          scientificName: row['scientific_name'] as String,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  static const _searchLimit = 20;

  /// The open database the search keys were built for.
  Database? _indexedDb;

  /// Search keys of every name in a temporary table, built on the first
  /// search: SQLite can't ignore accents by itself, and computing the keys
  /// again on each search would be slow.
  void _ensureSearchIndex() {
    final db = _db!;
    if (identical(_indexedDb, db)) return;
    db.createFunction(
      functionName: 'search_key',
      argumentCount: const AllowedArgumentCount(1),
      deterministic: true,
      function: (args) => (args.first as String? ?? '').searchKey(),
    );
    db.execute('DROP TABLE IF EXISTS temp.species_search');
    db.execute('CREATE TEMP TABLE species_search AS '
        'SELECT rowid AS id, search_key(popular_name) AS popular, '
        'search_key(scientific_name) AS scientific FROM external_species');
    _indexedDb = db;
  }

  Future<void> downloadAndUpdate() async {
    // 1. Download
    final url = 'https://ipt.jbrj.gov.br/jbrj/archive.do?r=lista_especies_flora_brasil';
    final client = http.Client();
    final dbFile = await _getDatabaseFile();
    final dir = await dbFile.parent.createTemp('flora');
    final tempDbFile = File(join(dir.path, 'new.db'));
    try {
      final response = await client.get(Uri.parse(url)).timeout(const Duration(minutes: 2));
      if (response.statusCode != 200) throw const ServerErrorException('Flora download failed');
      final bytes = response.bodyBytes;
      await Isolate.run(() => buildFlora(bytes, tempDbFile));
      if (!ref.mounted) return;
      _db?.close();
      try {
        await tempDbFile.rename(dbFile.path);
      } finally {
        if (ref.mounted) _db = sqlite3.open(dbFile.path);
      }
    } finally {
      client.close();
      await dir.delete(recursive: true);
    }
    // 5. Update date
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUpdateKey, DateTime.now().toIso8601String().split('T')[0]);
  }
}

List<List<dynamic>> floraRows(String input) =>
    const CsvToListConverter(fieldDelimiter: '\t', eol: '\n', shouldParseNumbers: false)
        .convert(input.replaceAll('\r\n', '\n'));

void buildFlora(List<int> bytes, File tempDbFile) {
    // 2. Unzip and Process
    final archive = ZipDecoder().decodeBytes(bytes);
    
    String? taxonContent;
    String? vernacularContent;

    for (final file in archive) {
      if (file.name == 'taxon.txt') {
        taxonContent = utf8.decode(file.content);
      }
      if (file.name == 'vernacularname.txt') {
        vernacularContent = utf8.decode(file.content);
      }
    }

    if (taxonContent == null || vernacularContent == null) {
      throw const ServerErrorException('Dataset files not found in ZIP');
    }

    final tempDb = sqlite3.open(tempDbFile.path);
    try {
    tempDb.execute('BEGIN');
    tempDb.execute('CREATE TABLE external_species (popular_name TEXT, scientific_name TEXT)');
    tempDb.execute('CREATE INDEX idx_popular_name ON external_species (popular_name)');

    final taxonMap = <String, String>{};
    final taxonLines = floraRows(taxonContent);
    final taxonHeader = taxonLines.first;
    final idIdx = taxonHeader.indexOf('id');
    final sciIdx = taxonHeader.indexOf('scientificName');

    for (var i = 1; i < taxonLines.length; i++) {
      final line = taxonLines[i];
      if (line.length > sciIdx) {
        taxonMap[line[idIdx].toString()] = line[sciIdx].toString();
      }
    }

    final vernacularLines = floraRows(vernacularContent);
    final vernHeader = vernacularLines.first;
    final vIdIdx = vernHeader.contains('taxonID') ? vernHeader.indexOf('taxonID') : vernHeader.indexOf('id');
    final vNameIdx = vernHeader.indexOf('vernacularName');

    final stmt = tempDb.prepare('INSERT INTO external_species VALUES (?, ?)');
    for (var i = 1; i < vernacularLines.length; i++) {
      final line = vernacularLines[i];
      if (line.length > vNameIdx) {
        final tId = line[vIdIdx].toString();
        if (taxonMap.containsKey(tId)) {
          stmt.execute([line[vNameIdx].toString(), taxonMap[tId]!]);
        }
      }
    }
    stmt.close();
    if (tempDb.select('SELECT 1 FROM external_species LIMIT 1').isEmpty) {
      throw const FormatException('Empty Flora');
    }
    tempDb.execute('COMMIT');
    } finally {
      tempDb.close();
    }
}
