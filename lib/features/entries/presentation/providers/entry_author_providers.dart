import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../workspaces/presentation/providers/workspace_providers.dart';
import '../../domain/entry_author.dart';

final _gardenMembersProvider =
    StreamProvider.autoDispose<Map<String, String>>((ref) {
  // A garden only on this device has one person behind it.
  if (!ref.watch(activeWorkspaceProvider).isLoggedIn) {
    return Stream.value(const {});
  }
  return ref.watch(appDatabaseProvider).entryAuthorsDao.watchMembers();
});

final _entryAuthorsProvider =
    StreamProvider.autoDispose<Map<String, EntryAuthor>>((ref) {
  final shared = ref.watch(_gardenMembersProvider
      .select((members) => (members.value?.length ?? 0) > 1));
  if (!shared) return Stream.value(const {});
  return ref.watch(appDatabaseProvider).entryAuthorsDao.watchAll();
});

/// Someone behind an entry. [email] is null for an account that left the
/// garden.
typedef EntryPerson = ({String? email, bool isMe});

/// Who recorded an entry and, when it was somebody else, who changed it
/// last. Null when unknown or when nobody else shares the garden.
final entryPeopleProvider = Provider.autoDispose
    .family<({EntryPerson author, EntryPerson? editor})?, String>(
        (ref, entryId) {
  final entry = ref
      .watch(_entryAuthorsProvider.select((authors) => authors.value?[entryId]));
  if (entry == null) return null;
  final members = ref.watch(_gardenMembersProvider).value ?? const {};
  final me = ref.watch(activeWorkspaceProvider).userEmail?.toLowerCase();

  EntryPerson person(String userId) {
    final email = members[userId];
    return (email: email, isMe: email != null && email.toLowerCase() == me);
  }

  final editor = entry.updatedBy;
  return (
    author: person(entry.createdBy),
    editor: editor == null || editor == entry.createdBy ? null : person(editor),
  );
});
