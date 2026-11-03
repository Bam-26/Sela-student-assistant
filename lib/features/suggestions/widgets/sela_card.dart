import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/suggestion_engine.dart';
import '../../../domain/entities/time_types.dart';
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
    final moved = await ref.read(suggestionActionsProvider).putHere(s);
    if (moved != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.suggestMoved(moved.title, MinutesOfDay.format(s.startMinutes)),
          ),
        ),
      );
    }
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
          : const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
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
    final text = Theme.of(context).textTheme;
    final s = suggestion;
    final w = s.window;
    final hasItem = s.item != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.lg,
        SelaSpacing.sm,
        SelaSpacing.lg,
        0,
      ),
      child: DecoratedBox(
        key: const ValueKey('selaCard'),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(SelaRadii.card),
          border: Border.all(color: t.line),
          boxShadow: [
            BoxShadow(
              color: t.ink.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SelaSpacing.md,
            SelaSpacing.md,
            SelaSpacing.xs,
            SelaSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SelaMascot(
                    mood: SelaMood.focus,
                    size: SelaMascotSize.card,
                  ),
                  const SizedBox(width: SelaSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.kind == SuggestionKind.meal
                              ? Fmt.timeRange(w.start, w.end)
                              : l10n.freeSlot(
                                  Fmt.timeRange(w.start, w.end),
                                  Fmt.duration(l10n, w.duration),
                                ),
                          key: const ValueKey('selaCardSlot'),
                          style: text.labelMedium?.copyWith(color: t.inkMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _headline(l10n, s),
                          key: const ValueKey('selaCardText'),
                          style: text.titleMedium,
                        ),
                        const SizedBox(height: SelaSpacing.xs),
                        Wrap(
                          spacing: SelaSpacing.sm,
                          children: [
                            // "Dinner time?" already says why.
                            if (s.kind != SuggestionKind.meal)
                              Text(
                                _reason(l10n, s),
                                style: text.labelSmall?.copyWith(
                                  color: s.reason == SuggestionReason.overdue
                                      ? t.danger
                                      : t.inkMuted,
                                ),
                              ),
                            if (hasItem)
                              Text(
                                l10n.suggestNeeds(
                                  Fmt.duration(l10n, s.needsMinutes),
                                ),
                                key: const ValueKey('selaCardNeeds'),
                                style: text.labelSmall?.copyWith(
                                  color: t.success,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (hasNext)
                    IconButton(
                      key: const ValueKey('selaCardNext'),
                      tooltip: l10n.suggestNext,
                      onPressed: onNext,
                      icon: const Icon(Icons.chevron_right),
                    ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: SelaSpacing.xs,
                children: [
                  TextButton(
                    key: const ValueKey('selaCardDismiss'),
                    onPressed: busy ? null : onDismiss,
                    child: Text(l10n.suggestDismiss),
                  ),
                  TextButton(
                    key: const ValueKey('selaCardLater'),
                    onPressed: busy ? null : onLater,
                    child: Text(l10n.suggestLater),
                  ),
                  FilledButton.tonal(
                    key: const ValueKey('selaCardPut'),
                    onPressed: busy ? null : onPutHere,
                    child: Text(
                      hasItem ? l10n.suggestPutHere : l10n.suggestGotIt,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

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
