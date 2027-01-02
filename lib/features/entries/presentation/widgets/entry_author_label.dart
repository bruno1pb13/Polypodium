import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/entry_author_providers.dart';

/// "Por ana@…" under an entry of a garden with more than one member; nothing
/// otherwise.
class EntryAuthorLabel extends ConsumerWidget {
  const EntryAuthorLabel({super.key, required this.entryId, this.color});

  final String entryId;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(entryPeopleProvider(entryId));
    if (people == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final color =
        this.color ?? Theme.of(context).colorScheme.onSurfaceVariant;

    String name(EntryPerson person) => person.isMe
        ? l10n.entryAuthorYou
        : person.email ?? l10n.entryAuthorGone;

    final editor = people.editor;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          ExcludeSemantics(
              child: Icon(Icons.person_outline, size: 14, color: color)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              [
                l10n.entryAuthorBy(name(people.author)),
                if (editor != null) l10n.entryAuthorEditedBy(name(editor)),
              ].join(' · '),
              style: TextStyle(color: color, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
