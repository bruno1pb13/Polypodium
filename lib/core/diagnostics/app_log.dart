import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DriftWrappedException;
// What a database opened in a background isolate throws.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show SqliteException;

/// Small rotating log of failures, kept only on this device. Nothing sends
/// it anywhere: the user exports it from Settings › About when asking for
/// help.
///
/// It must never hold secrets or garden contents, so errors go through
/// [describeError] (which leaves out the values some exceptions carry) and
/// every line through [redact].
class AppLog {
  AppLog({this.maxBytes = 128 * 1024});

  static final instance = AppLog();

  /// Size at which the current file becomes the `.1` one, replacing it: the
  /// log never takes more than twice this.
  final int maxBytes;

  static const fileName = 'polypodium.log';

  Directory? _dir;

  /// Serialises the writes of this isolate.
  Future<void> _queue = Future.value();

  /// Lines logged before [init] found the directory.
  final _early = <String>[];
  static const _maxEarlyLines = 100;

  File get _file => File(p.join(_dir!.path, fileName));
  File get _previous => File(p.join(_dir!.path, '$fileName.1'));

  /// Starts writing to [directory], by default the app's private support
  /// directory. Needed once per isolate; never throws.
  Future<void> init({Directory? directory}) async {
    if (_dir != null) return;
    try {
      final dir = directory ?? await getApplicationSupportDirectory();
      await dir.create(recursive: true);
      _dir = dir;
    } catch (e) {
      debugPrint('[AppLog] No directory to log to: ${describeError(e)}');
      return;
    }
    final early = _early.toList();
    _early.clear();
    for (final line in early) {
      _append(line);
    }
    await _queue;
  }

  /// Logs [message] under [tag]. With an [error], what [describeError] says
  /// of it is added, and the app's own frames of [stack].
  void write(String tag, String message, {Object? error, StackTrace? stack}) {
    final text = StringBuffer('[$tag] ${redact(message)}');
    if (error != null) text.write(': ${describeError(error)}');
    if (stack != null) text.write(_frames(stack));
    debugPrint('$text');
    final line = '${DateTime.now().toIso8601String()} $text\n';
    if (_dir == null) {
      if (_early.length < _maxEarlyLines) _early.add(line);
      return;
    }
    _append(line);
  }

  void _append(String line) {
    _queue = _queue.then((_) async {
      try {
        await _file.writeAsString(line, mode: FileMode.append);
        if (await _file.length() > maxBytes) {
          await _file.rename(_previous.path);
        }
      } catch (_) {
        // Logging must never be what breaks the app.
      }
    });
  }

  /// Everything kept, oldest first.
  Future<String> read() async {
    if (_dir == null) return _early.join();
    await _queue;
    final text = StringBuffer();
    for (final file in [_previous, _file]) {
      try {
        if (await file.exists()) {
          text.write(utf8.decode(await file.readAsBytes(),
              allowMalformed: true));
        }
      } catch (_) {
        // A file the OS won't let us read is just missing from the export.
      }
    }
    return text.toString();
  }

  static String _frames(StackTrace stack) {
    final frames = stack
        .toString()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(12);
    return frames.map((line) => '\n    ${redact(line)}').join();
  }
}

/// What the log says about [error]: its type and message, without the user
/// data some exceptions quote (SQL parameters, the text that failed to
/// parse, the value of an invalid argument).
String describeError(Object error) => switch (error) {
      SqliteException(:final extendedResultCode, :final message) =>
        'SqliteException($extendedResultCode): ${redact(message)}',
      DriftWrappedException(:final cause?) =>
        'DriftWrappedException: ${describeError(cause)}',
      DriftWrappedException() => 'DriftWrappedException',
      DriftRemoteException(:final remoteCause) =>
        'DriftRemoteException: ${describeError(remoteCause)}',
      FormatException(:final message, :final offset) =>
        'FormatException: ${_firstLine(message)}'
            '${offset == null ? '' : ' (at $offset)'}',
      ArgumentError(:final name, :final message) =>
        '${error.runtimeType}${name == null ? '' : ' ($name)'}: '
            '${_firstLine('$message')}',
      ClientException(:final message, :final uri) =>
        'ClientException: ${_firstLine(message)}'
            '${uri == null ? '' : ' (${uri.host})'}',
      _ => _firstLine(_withType(error)),
    };

String _withType(Object error) {
  final type = '${error.runtimeType}';
  final text = '$error';
  return text.contains(type) ? text : '$type: $text';
}

String _firstLine(String text) {
  final line = text.trimLeft().split('\n').first;
  return redact(line.length > 300 ? '${line.substring(0, 300)}…' : line);
}

final _secrets = <(RegExp, String)>[
  // Authorization headers, JWTs and MCP tokens wherever they appear.
  (RegExp(r'bearer\s+\S+', caseSensitive: false), 'Bearer ***'),
  (RegExp(r'eyJ[\w-]+\.[\w-]+(\.[\w-]*)?'), '***'),
  (RegExp(r'pmcp_\w+'), 'pmcp_***'),
  // key=value and "key": "value".
  (
    RegExp(
        r'''(["']?\w*(?:password|senha|token|secret|authorization)\w*["']?\s*[:=]\s*)("[^"]*"|'[^']*'|[^\s,;&}]+)''',
        caseSensitive: false),
    r'$1***'
  ),
  // user:password@ in an address.
  (RegExp(r'://[^/\s@]+@'), '://***@'),
  (RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '***@***'),
  // The account name in desktop paths.
  (RegExp(r'((?:/home|/Users|\\Users)[/\\])[^/\\\s]+'), r'$1***'),
];

/// [text] without tokens, passwords, e-mails and the OS account name.
String redact(String text) {
  var result = text;
  for (final (pattern, replacement) in _secrets) {
    result = result.replaceAllMapped(
        pattern,
        (m) => replacement.startsWith(r'$1')
            ? '${m[1]}${replacement.substring(2)}'
            : replacement);
  }
  return result;
}
