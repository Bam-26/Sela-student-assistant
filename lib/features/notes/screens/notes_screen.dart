import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/note_search.dart';
import '../../../domain/entities/item.dart';
import '../../items/providers.dart';

/// More → Notes (SPEC F13): searchable list of markdown notes.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _searchTag(String tag) => setState(() => _search.text = '#$tag');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notesAsync = ref.watch(itemsOfTypeProvider(ItemType.note));
    final notes = notesAsync.value ?? const <Item>[];
    final mood = SelaMood.forTime(ref.watch(nowProvider));
    final results = searchNotes(notes, _search.text);
    final tags = {
      for (final n in notes)
        for (final tag in n.tags) tag.toLowerCase(),
    }.toList()..sort();

    void create() => context.push(AppRoutes.newNote);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreNotes)),
      floatingActionButton: notes.isEmpty
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('noteAdd'),
              onPressed: create,
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.noteNew),
            ),
      body: !notesAsync.hasValue
          ? (notesAsync.hasError
                ? ErrorState(
                    onRetry: () =>
                        ref.invalidate(itemsOfTypeProvider(ItemType.note)),
                  )
                : const LoadingState())
          : notes.isEmpty
          ? EmptyState(
              message: l10n.emptyNotes,
              mood: mood,
              action: FilledButton.tonalIcon(
                key: const ValueKey('noteAddEmpty'),
                onPressed: create,
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.noteNew),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.lg,
                SelaSpacing.sm,
                SelaSpacing.lg,
                96,
              ),
              children: [
                TextField(
                  key: const ValueKey('notesSearch'),
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.notesSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.actionCancel,
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: SelaSpacing.sm),
                  Wrap(
                    spacing: SelaSpacing.sm,
                    runSpacing: SelaSpacing.xs,
                    children: [
                      for (final tag in tags)
                        ActionChip(
                          label: Text('#$tag'),
                          onPressed: () => _searchTag(tag),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: SelaSpacing.md),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(SelaSpacing.xl),
                    child: Text(
                      l10n.notesNoResults,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: SelaTokens.of(context).inkMuted),
                    ),
                  ),
                for (final note in results) _NoteCard(note: note),
              ],
            ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final Item note;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final snippet = note.body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(2)
        .join(' ');
    return Card(
      key: ValueKey('note-${note.id}'),
      child: ListTile(
        title: Text(note.title.isEmpty ? l10n.noteUntitled : note.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (snippet.isNotEmpty)
              Text(
                snippet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: t.inkMuted),
              ),
            if (note.tags.isNotEmpty)
              Text(
                note.tags.map((tag) => '#$tag').join(' '),
                style: TextStyle(color: t.brand),
              ),
          ],
        ),
        onTap: () => context.push(AppRoutes.note(note.id)),
      ),
    );
  }
}
