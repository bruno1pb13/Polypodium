// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry_authors_dao.dart';

// ignore_for_file: type=lint
mixin _$EntryAuthorsDaoMixin on DatabaseAccessor<AppDatabase> {
  $EntryAuthorsTableTable get entryAuthorsTable =>
      attachedDatabase.entryAuthorsTable;
  $GardenMembersTableTable get gardenMembersTable =>
      attachedDatabase.gardenMembersTable;
  EntryAuthorsDaoManager get managers => EntryAuthorsDaoManager(this);
}

class EntryAuthorsDaoManager {
  final _$EntryAuthorsDaoMixin _db;
  EntryAuthorsDaoManager(this._db);
  $$EntryAuthorsTableTableTableManager get entryAuthorsTable =>
      $$EntryAuthorsTableTableTableManager(
          _db.attachedDatabase, _db.entryAuthorsTable);
  $$GardenMembersTableTableTableManager get gardenMembersTable =>
      $$GardenMembersTableTableTableManager(
          _db.attachedDatabase, _db.gardenMembersTable);
}
