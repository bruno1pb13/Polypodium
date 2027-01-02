import 'package:drift/drift.dart';

/// Who recorded each entry, as told by the server next to the row it sends.
/// Local only and apart from the entries: it takes no part in LWW and is
/// never pushed. Entries from before the server kept the author have no row.
@DataClassName('EntryAuthorRow')
class EntryAuthorsTable extends Table {
  @override
  String get tableName => 'entry_authors';

  TextColumn get entryId => text()();

  /// Ids of server accounts; see [GardenMembersTable].
  TextColumn get createdBy => text()();
  TextColumn get updatedBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {entryId};
}

/// The accounts sharing the garden, kept to put a name to
/// [EntryAuthorsTable] offline. Local only, replaced whole.
@DataClassName('GardenMemberRow')
class GardenMembersTable extends Table {
  @override
  String get tableName => 'garden_members';

  TextColumn get userId => text()();
  TextColumn get email => text()();

  @override
  Set<Column> get primaryKey => {userId};
}
