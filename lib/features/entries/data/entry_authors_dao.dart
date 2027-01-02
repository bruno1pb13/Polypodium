import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/entry_author.dart';

part 'entry_authors_dao.g.dart';

@DriftAccessor(tables: [EntryAuthorsTable, GardenMembersTable])
class EntryAuthorsDao extends DatabaseAccessor<AppDatabase>
    with _$EntryAuthorsDaoMixin {
  EntryAuthorsDao(super.db);

  /// Every known author by entry id.
  Stream<Map<String, EntryAuthor>> watchAll() =>
      select(entryAuthorsTable).watch().map((rows) => {
            for (final row in rows)
              row.entryId: EntryAuthor(
                  createdBy: row.createdBy, updatedBy: row.updatedBy),
          });

  Future<void> saveAll(Map<String, EntryAuthor> authors) =>
      batch((b) => b.insertAllOnConflictUpdate(entryAuthorsTable, [
            for (final MapEntry(key: entryId, value: author)
                in authors.entries)
              EntryAuthorsTableCompanion.insert(
                entryId: entryId,
                createdBy: author.createdBy,
                updatedBy: Value(author.updatedBy),
              ),
          ]));

  /// E-mail of each account sharing the garden, by user id.
  Stream<Map<String, String>> watchMembers() =>
      select(gardenMembersTable).watch().map(
          (rows) => {for (final row in rows) row.userId: row.email});

  Future<void> replaceMembers(Map<String, String> emails) =>
      transaction(() async {
        await delete(gardenMembersTable).go();
        await batch((b) => b.insertAll(gardenMembersTable, [
              for (final MapEntry(key: userId, value: email) in emails.entries)
                GardenMembersTableCompanion.insert(
                    userId: userId, email: email),
            ]));
      });
}
