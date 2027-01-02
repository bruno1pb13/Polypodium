/// The server accounts behind an entry of a garden shared by several people:
/// who recorded it and who changed it last.
class EntryAuthor {
  final String createdBy;
  final String? updatedBy;

  const EntryAuthor({required this.createdBy, this.updatedBy});

  @override
  bool operator ==(Object other) =>
      other is EntryAuthor &&
      other.createdBy == createdBy &&
      other.updatedBy == updatedBy;

  @override
  int get hashCode => Object.hash(createdBy, updatedBy);
}
