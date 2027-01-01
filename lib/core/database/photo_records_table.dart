import 'package:drift/drift.dart';

/// What became of the photo file of an entry or entry photo on its way to or
/// from the server. Local only: it tells which files the server already has,
/// and which transfers can't work right now and are tried again later without
/// holding back the rest of the sync.
@DataClassName('PhotoRecordRow')
class PhotoRecordsTable extends Table {
  @override
  String get tableName => 'photo_records';

  /// Id of the entry or entry photo.
  TextColumn get entityId => text()();
  TextColumn get entityType => text()();

  /// Name of a PhotoRecordStatus.
  TextColumn get status => text()();

  /// Stored: the file's key on the server. Download failed: the key the
  /// server doesn't have. Upload failed: the key of an earlier photo the
  /// server still has, if any.
  TextColumn get photoKey => text().nullable()();

  /// The row's local file when this was recorded; a row pointing at another
  /// one since has outgrown the record.
  TextColumn get photoPath => text().nullable()();

  /// Last attempt.
  DateTimeColumn get checkedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {entityId};
}
