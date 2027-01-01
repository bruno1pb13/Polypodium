import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/notifications/notification_service.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp());
  tearDown(() => dir.delete(recursive: true));

  test('the app and a background isolate share the file through a WAL',
      () async {
    final file = File('${dir.path}/ws.db');
    final app = AppDatabase.forTesting(AppDatabase.openFile(file));
    Future<Object?> pragma(AppDatabase db, String name) async =>
        (await db.customSelect('PRAGMA $name').getSingle()).data.values.single;

    expect(await pragma(app, 'journal_mode'), 'wal');
    expect(await pragma(app, 'busy_timeout'), 5000);

    final background = NotificationService.openIsolateDatabase(file, null);
    expect(await pragma(background, 'journal_mode'), 'wal');
    // A write left open in the app doesn't stop the other side from reading,
    // and each side sees the other's committed writes.
    final soils = (await background.soilsDao.getAllSoils()).length;
    await app.transaction(() async {
      final rev = await app.syncMetaDao.nextRev();
      await app.soilsDao.softDelete('loamy',
          deletedAt: DateTime(2026, 1, 1), rev: rev);
      expect(await background.soilsDao.getAllSoils(), hasLength(soils));
    });
    expect(await background.soilsDao.getAllSoils(), hasLength(soils - 1));

    await background.close();
    await app.close();
    // The last connection folds the log back into the file.
    expect(File('${file.path}-wal').existsSync(), isFalse);
  });
}
