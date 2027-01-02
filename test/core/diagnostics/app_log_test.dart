import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:polypodium/core/diagnostics/app_log.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('app-log-'));
  tearDown(() => dir.delete(recursive: true));

  group('redact', () {
    test('removes tokens, passwords, e-mails and user names', () {
      const jwt = 'eyJhbGciOi.eyJzdWIiOi.c2lnbmF0dXJl';
      final text = redact('Authorization: Bearer $jwt | $jwt | pmcp_abc123 | '
          '{"password": "hunter 2", "token":"xyz"} | senha=segredo | '
          'registrationToken: r3g | https://ana:pw@srv.test/x | '
          'ana@example.com | /home/ana/plantas.db');
      for (final secret in [
        'eyJ', 'abc123', 'hunter', 'xyz', 'segredo', 'r3g', 'pw@', 'ana',
      ]) {
        expect(text, isNot(contains(secret)));
      }
      expect(text, contains('srv.test'));
      expect(text, contains('plantas.db'));
    });
  });

  group('describeError', () {
    test('leaves the values of a failed SQL statement out', () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      db.execute('CREATE TABLE t (id TEXT PRIMARY KEY, note TEXT)');
      db.execute('INSERT INTO t VALUES (?, ?)', ['1', 'minha nota secreta']);
      try {
        db.execute('INSERT INTO t VALUES (?, ?)', ['1', 'minha nota secreta']);
        fail('should violate the primary key');
      } on SqliteException catch (e) {
        expect('$e', contains('minha nota secreta'));
        expect(describeError(e), isNot(contains('minha nota')));
        expect(describeError(e), contains('UNIQUE'));
      }
    });

    test('leaves the text that failed to parse out', () {
      const e = FormatException('Unexpected character', '{"note":"oi"}', 3);
      expect(describeError(e), 'FormatException: Unexpected character (at 3)');
      expect(describeError(ArgumentError.value('minha nota', 'note', 'bad')),
          isNot(contains('minha nota')));
    });

    test('keeps only the host of a failed request', () {
      final e = ClientException('Connection refused',
          Uri.parse('https://srv.test/api?email=ana@example.com'));
      expect(describeError(e), 'ClientException: Connection refused (srv.test)');
    });
  });

  test('keeps what was logged before the directory was known', () async {
    final log = AppLog()..write('Startup', 'early');
    await log.init(directory: dir);
    log.write('Startup', 'late');
    final text = await log.read();
    expect(text.indexOf('early'), lessThan(text.indexOf('late')));
    expect(text, contains('early'));
  });

  test('rotates: the log stays small and keeps the latest lines', () async {
    final log = AppLog(maxBytes: 1000);
    await log.init(directory: dir);
    for (var i = 0; i < 100; i++) {
      log.write('Test', 'line $i ${'x' * 40}');
    }
    final text = await log.read();
    expect(text, contains('line 99'));
    expect(text, isNot(contains('line 0 ')));
    var total = 0;
    for (final file in dir.listSync().cast<File>()) {
      total += file.lengthSync();
    }
    expect(total, lessThan(2200));
  });
}
