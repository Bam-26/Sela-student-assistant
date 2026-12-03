import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stempel.dart';
import '../../../core/widgets/today_button.dart';
import '../../../domain/engines/note_search.dart';
import '../../../domain/entities/item.dart';
import '../../items/providers.dart';
import '../widgets/note_card.dart';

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
    final t = SelaTokens.of(context);
    final notesAsync = ref.watch(itemsOfTypeProvider(ItemType.note));
    final today = ref.watch(todayProvider);
    final notes = notesAsync.value ?? const <Item>[];
    final results = searchNotes(notes, _search.text);
    final tags = {
      for (final n in notes)
        for (final tag in n.tags) tag.toLowerCase(),
    }.toList()..sort();

    void create() => context.push(AppRoutes.newNote);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('notesBack'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.today);
            }
          },
        ),
        leadingWidth: 52,
        titleSpacing: 0,
        title: Text(l10n.moreNotes, style: SelaType.display(28, color: t.ink)),
        actions: const [TodayButton()],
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
                SelaSpacing.xl,
              ),
              children: [
                TextField(
                  key: const ValueKey('notesSearch'),
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.notesSearchHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 44,
                    ),
                    filled: true,
                    fillColor: t.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(color: t.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(color: t.ink),
                    ),
                    prefixIcon: const Icon(Icons.search, size: 18),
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
                ...[
                  const SizedBox(height: SelaSpacing.sm),
                  Wrap(
                    spacing: SelaSpacing.sm,
                    runSpacing: SelaSpacing.xs,
                    children: [
                      Transform.rotate(
                        angle: _search.text.isEmpty ? -0.04 : 0,
                        child: ActionChip(
                          labelStyle: SelaType.display(
                            13,
                            color: t.ink,
                            weight: FontWeight.w600,
                          ),
                          backgroundColor: t.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2),
                          ),
                          label: Text(
                            Localizations.localeOf(context).languageCode == 'id'
                                ? 'SEMUA'
                                : 'ALL',
                          ),
                          side: BorderSide(
                            color: _search.text.isEmpty ? t.ink : t.line,
                          ),
                          onPressed: () => setState(_search.clear),
                        ),
                      ),
                      for (final tag in tags)
                        ActionChip(
                          labelStyle: SelaType.display(
                            13,
                            color: t.ink,
                            weight: FontWeight.w600,
                          ),
                          backgroundColor: t.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2),
                          ),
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
                for (final note in results) NoteCard(note: note, today: today),
                const SizedBox(height: 8),
                Material(
                  key: const ValueKey('noteAdd'),
                  color: Colors.transparent,
                  shape: TicketBorder(
                    stubWidth: 0,
                    notch: 0,
                    radius: 2,
                    outline: t.line,
                  ),
                  child: InkWell(
                    onTap: create,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, size: 18, color: t.ink),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.noteNew,
                              style: SelaType.display(
                                16,
                                color: t.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
