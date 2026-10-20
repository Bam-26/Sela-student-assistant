import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';

enum _SomedayAction { promote, edit, delete }

/// Someday tab (SPEC F12): undated ideas; add, promote to a task, delete.
class SomedayScreen extends ConsumerWidget {
  const SomedayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ideasAsync = ref.watch(itemsOfTypeProvider(ItemType.someday));
    final ideas = [...?ideasAsync.value]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final mood = SelaMood.forTime(ref.watch(nowProvider));

    void add() => showItemEditor(context, type: ItemType.someday);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSomeday)),
      floatingActionButton: ideas.isEmpty
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('somedayAdd'),
              onPressed: add,
              icon: const Icon(Icons.add),
              label: Text(l10n.somedayAdd),
            ),
      body: !ideasAsync.hasValue
          ? (ideasAsync.hasError
                ? ErrorState(
                    onRetry: () =>
                        ref.invalidate(itemsOfTypeProvider(ItemType.someday)),
                  )
                : const LoadingState())
          : ideas.isEmpty
          ? EmptyState(
              message: l10n.emptySomeday,
              mood: mood,
              action: FilledButton.tonalIcon(
                key: const ValueKey('somedayAddEmpty'),
                onPressed: add,
                icon: const Icon(Icons.add),
                label: Text(l10n.somedayAdd),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.lg,
                SelaSpacing.sm,
                SelaSpacing.lg,
                96,
              ),
              children: [for (final idea in ideas) _IdeaCard(idea: idea)],
            ),
    );
  }
}

class _IdeaCard extends ConsumerWidget {
  const _IdeaCard({required this.idea});

  final Item idea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final estimate = idea.estimateMinutes;
    final meta = [
      if (estimate != null) Fmt.duration(l10n, estimate),
      ...idea.tags.map((tag) => '#$tag'),
    ].join(' · ');
    return Card(
      key: ValueKey('idea-${idea.id}'),
      child: ListTile(
        leading: Icon(Icons.bookmark_border, color: t.brand),
        title: Text(idea.title),
        subtitle: meta.isEmpty
            ? null
            : Text(meta, style: TextStyle(color: t.inkMuted)),
        onTap: () => showItemEditor(context, item: idea),
        trailing: PopupMenuButton<_SomedayAction>(
          key: ValueKey('ideaMenu-${idea.id}'),
          onSelected: (a) => _run(context, ref, a),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: _SomedayAction.promote,
              child: Text(l10n.somedayPromote),
            ),
            PopupMenuItem(
              value: _SomedayAction.edit,
              child: Text(l10n.actionEdit),
            ),
            PopupMenuItem(
              value: _SomedayAction.delete,
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    _SomedayAction action,
  ) async {
    switch (action) {
      case _SomedayAction.promote:
        await _promote(context, ref);
      case _SomedayAction.edit:
        await showItemEditor(context, item: idea);
      case _SomedayAction.delete:
        await runItemAction(context, ref, idea, ItemMenuAction.delete);
    }
  }

  Future<void> _promote(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    final picked = await showDatePicker(
      context: context,
      helpText: l10n.somedayPromoteHelp,
      initialDate: today.addDays(1).toDateTime(),
      firstDate: today.toDateTime(),
      lastDate: today.addDays(365 * 2).toDateTime(),
    );
    if (picked == null || !context.mounted) return;
    final date = LocalDate.fromDateTime(picked);
    await ref.read(itemActionsProvider).promoteToTask(idea, date);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.somedayPromoted(Fmt.date(context, date)))),
    );
  }
}
