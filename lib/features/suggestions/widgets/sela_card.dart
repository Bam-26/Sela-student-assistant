import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../core/widgets/stempel.dart';
import '../../../core/widgets/tear_line.dart';
import '../../../domain/engines/suggestion_engine.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/item_change.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_feedback.dart';
import '../providers.dart';

/// The floating Sela card on Today (SPEC F7, DESIGN): one suggestion at a
/// time, "›" cycles. Springs in; hidden when there is nothing to suggest.
class SelaCard extends ConsumerStatefulWidget {
  const SelaCard({super.key});

  @override
  ConsumerState<SelaCard> createState() => _SelaCardState();
}

class _SelaCardState extends ConsumerState<SelaCard> {
  String? _key;
  int _index = 0;
  bool _busy = false;

  Suggestion? _current(List<Suggestion> list) {
    if (list.isEmpty) return null;
    final found = list.indexWhere((s) => s.key == _key);
    // The shown one went away (moved, dismissed): stay at the same place.
    _index = found >= 0 ? found : _index.clamp(0, list.length - 1);
    return list[_index];
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _putHere(Suggestion s) => _run(() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ({Item item, ItemChange? change}) result;
    try {
      result = await ref.read(suggestionActionsProvider).putHereChange(s);
    } on Object {
      messenger.showSnackBar(selaSnackBar(content: Text(l10n.itemSaveFailed)));
      return;
    }
    final moved = result.item;
    final change = result.change;
    final message = l10n.suggestMoved(
      moved.title,
      MinutesOfDay.format(
        moved.startAt == null
            ? s.startMinutes
            : MinutesOfDay.fromDateTime(moved.startAt!),
      ),
    );
    if (change == null) {
      // Already planned earlier: nothing new to take back.
      messenger.showSnackBar(selaSnackBar(content: Text(message)));
      return;
    }
    final actions = ref.read(itemActionsProvider);
    showUndoFeedback(messenger, l10n, message, () => actions.undo(change));
  });

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(suggestionsProvider).value ?? const [];
    final current = _current(list);
    _key = current?.key;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 240),
      switchInCurve: const Cubic(0.23, 1, 0.32, 1),
      switchOutCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(animation),
          child: SizeTransition(sizeFactor: animation, child: child),
        ),
      ),
      child: current == null
          ? const SizedBox(width: double.infinity, key: ValueKey('noCard'))
          : _CardBody(
              key: ValueKey(current.key),
              suggestion: current,
              hasNext: list.length > 1,
              busy: _busy,
              onPutHere: () => _putHere(current),
              onLater: () => _run(
                () => ref.read(suggestionActionsProvider).later(current),
              ),
              onDismiss: () => _run(
                () => ref.read(suggestionActionsProvider).dismiss(current),
              ),
              onNext: () => setState(() {
                _index = (_index + 1) % list.length;
                _key = list[_index].key;
              }),
            ),
    );
  }
}

/// Design D: a stub on top (Sela, the question, the stamp), a tear line
/// across, then the title at full width so long titles have room.
class _CardBody extends StatelessWidget {
  const _CardBody({
    super.key,
    required this.suggestion,
    required this.hasNext,
    required this.busy,
    required this.onPutHere,
    required this.onLater,
    required this.onDismiss,
    required this.onNext,
  });

  final Suggestion suggestion;
  final bool hasNext;
  final bool busy;
  final VoidCallback onPutHere;
  final VoidCallback onLater;
  final VoidCallback onDismiss;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final s = suggestion;
    final w = s.window;
    final item = s.item;
    final (lead, title) = switch (s.kind) {
      SuggestionKind.doTask => (l10n.suggestDoTaskLead, item!.title),
      SuggestionKind.someday => (l10n.suggestSomedayLead, item!.title),
      SuggestionKind.meal => (l10n.reasonMealTime, _headline(l10n, s)),
      SuggestionKind.rest => (l10n.reasonBreather, _headline(l10n, s)),
    };
    final urgent =
        s.reason == SuggestionReason.overdue ||
        s.reason == SuggestionReason.dueToday;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        SelaSpacing.sm,
        SelaSpacing.md,
        SelaSpacing.sm,
      ),
      child: Material(
        key: const ValueKey('selaCard'),
        color: t.surface,
        borderRadius: BorderRadius.circular(SelaRadii.card),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: const Color(0xFF34466F),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  SelaSpacing.md,
                  SelaSpacing.sm,
                  hasNext ? 0 : SelaSpacing.md,
                  SelaSpacing.sm,
                ),
                child: Row(
                  children: [
                    const SelaMascot(
                      mood: SelaMood.focus,
                      size: SelaMascotSize.inline,
                    ),
                    const SizedBox(width: SelaSpacing.sm),
                    // The stamp sits after the question and drops under it
                    // when there is no room (long words, large text).
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: SelaSpacing.sm,
                        runSpacing: SelaSpacing.xs,
                        children: [
                          // The title below speaks the whole sentence.
                          ExcludeSemantics(
                            child: Text(
                              lead,
                              key: const ValueKey('selaCardLead'),
                              style: SelaType.display(16, color: Colors.white),
                            ),
                          ),
                          if (item != null)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: StampLabel(
                                label: _reason(l10n, s),
                                color: urgent ? SelaStamp.red : SelaStamp.ink,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (hasNext)
                      IconButton(
                        key: const ValueKey('selaCardNext'),
                        tooltip: l10n.suggestNext,
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: onNext,
                        color: Colors.white,
                        icon: const Icon(Icons.chevron_right),
                      ),
                  ],
                ),
              ),
            ),
            const TearLine(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.md,
                SelaSpacing.sm,
                SelaSpacing.xs,
                SelaSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    label: _headline(l10n, s),
                    excludeSemantics: true,
                    child: Text(
                      title,
                      key: const ValueKey('selaCardText'),
                      // The card is pinned above the input bar: keep it short.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SelaType.display(22, color: t.ink, height: 1.05),
                    ),
                  ),
                  const SizedBox(height: 2),
                  OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    overflowSpacing: 2,
                    children: [
                      Text(
                        Fmt.timeRange(w.start, w.end),
                        key: const ValueKey('selaCardSlot'),
                        style: SelaType.display(20, color: t.inkMuted),
                      ),
                      Wrap(
                        alignment: WrapAlignment.end,
                        children: [
                          TextButton(
                            key: const ValueKey('selaCardDismiss'),
                            style: _tight,
                            onPressed: busy ? null : onDismiss,
                            child: Text(l10n.suggestDismiss),
                          ),
                          TextButton(
                            key: const ValueKey('selaCardLater'),
                            style: _tight,
                            onPressed: busy ? null : onLater,
                            child: Text(l10n.suggestLater),
                          ),
                          FilledButton(
                            key: const ValueKey('selaCardPut'),
                            style: _tight,
                            onPressed: busy ? null : onPutHere,
                            child: Text(
                              item != null
                                  ? l10n.suggestPutHere
                                  : l10n.suggestGotIt,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Narrower buttons so all three fit on one row of a small phone.
  static const _tight = ButtonStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: SelaSpacing.sm),
    ),
    minimumSize: WidgetStatePropertyAll(Size(44, 44)),
  );

  /// The whole sentence, for screen readers and meal/rest titles.
  static String _headline(AppLocalizations l10n, Suggestion s) =>
      switch (s.kind) {
        SuggestionKind.doTask => l10n.suggestDoTask(s.item!.title),
        SuggestionKind.someday => l10n.suggestSomeday(s.item!.title),
        SuggestionKind.meal =>
          s.meal == MealType.lunch ? l10n.suggestLunch : l10n.suggestDinner,
        SuggestionKind.rest => l10n.suggestRest,
      };

  static String _reason(AppLocalizations l10n, Suggestion s) =>
      switch (s.reason) {
        SuggestionReason.overdue => l10n.reasonOverdue,
        SuggestionReason.dueToday => l10n.reasonDueToday,
        SuggestionReason.dueTomorrow => l10n.reasonDueTomorrow,
        SuggestionReason.dueInDays => l10n.reasonDueInDays(s.dueInDays ?? 2),
        SuggestionReason.noDueDate => l10n.reasonNoDueDate,
        SuggestionReason.somedayIdea => l10n.reasonSomeday,
        SuggestionReason.mealTime => l10n.reasonMealTime,
        SuggestionReason.breather => l10n.reasonBreather,
      };
}
