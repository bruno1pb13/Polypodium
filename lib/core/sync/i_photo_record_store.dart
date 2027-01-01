enum PhotoRecordStatus { stored, uploadFailed, downloadFailed }

/// What is known about one photo's transfer (see PhotoRecordsTable).
class PhotoRecord {
  const PhotoRecord({
    required this.entityType,
    required this.entityId,
    required this.status,
    this.photoKey,
    this.photoPath,
  });

  final String entityType;
  final String entityId;
  final PhotoRecordStatus status;
  final String? photoKey;
  final String? photoPath;

  PhotoRecord copyWith({PhotoRecordStatus? status, String? photoPath}) =>
      PhotoRecord(
        entityType: entityType,
        entityId: entityId,
        status: status ?? this.status,
        photoKey: photoKey,
        photoPath: photoPath ?? this.photoPath,
      );
}

/// Bookkeeping of photo transfers, kept apart from the rows themselves.
abstract interface class IPhotoRecordStore {
  Future<PhotoRecord?> get(String entityId);

  /// Saves [record] as attempted now.
  Future<void> save(PhotoRecord record);
  Future<void> forget(String entityId);

  /// Failed records of [status] last tried before [before], oldest first,
  /// whose row still has the photo they were recorded for. Outgrown ones are
  /// forgotten.
  Future<List<PhotoRecord>> due(PhotoRecordStatus status,
      {required DateTime before, required int limit});

  /// Points the row of [record] at the file finally downloaded to
  /// [photoPath]. A local fact: nothing to push.
  Future<void> attach(PhotoRecord record, String photoPath);

  /// Marks the row of [record] as changed here, so it is pushed again now
  /// that its photo can go along.
  Future<void> requeue(PhotoRecord record);
}
