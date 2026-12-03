import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/greeting.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hide_with_keyboard.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../briefing/providers.dart';
import '../../briefing/widgets/close_day_sheet.dart';
import '../../input/providers.dart';
import '../../input/widgets/smart_input_bar.dart';
import '../../inspiration/widgets/inspiration_line.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../suggestions/widgets/sela_card.dart';
import '../day_changes.dart';
import '../header_mood.dart';
import '../providers.dart';
import '../widgets/day_timeline.dart';
import '../widgets/today_sections.dart';

/// Today tab (SPEC F2): header, timeline, due soon, unscheduled, the
/// floating Sela card and the input bar.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider);
    final today = LocalDate.fromDateTime(now);
    final timeMood = SelaMood.forTime(now);
    final day = ref.watch(dayTimelineProvider(today));
    final mood = headerMood(day.value, timeMood);

    void add() => showItemEditor(context, date: today);

    // A tapped evening notification asks for the "Close the day" sheet.
    if (ref.watch(closeDayRequestProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || !ref.read(closeDayRequestProvider)) return;
        ref.read(closeDayRequestProvider.notifier).clear();
        showCloseDaySheet(context);
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => ref.read(nowProvider.notifier).refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    SelaSpacing.md,
                    SelaSpacing.lg,
                    SelaSpacing.md,
                    SelaSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                        now: now,
                        mood: mood,
                        week: day.value?.academicWeek,
                      ),
                      const InspirationLine(),
                      if (day.value case final data?)
                        _ChangesLine(count: dayChangeCount(data.entries)),
                      const SizedBox(height: SelaSpacing.md),
                      if (day.value case final data?)
                        ..._content(context, ref, data)
                      else if (day.hasError)
                        ErrorState(onRetry: () => retryScheduleSource(ref))
                      else
                        const LoadingState(),
                    ],
                  ),
                ),
              ),
            ),
            // The keyboard leaves no room for both, and typing comes first.
            const HideWithKeyboard(child: SelaCard()),
            SmartInputBar(onManualAdd: add, mood: timeMood),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    DayTimelineData data,
  ) {
    final l10n = AppLocalizations.of(context);
    final unscheduled = unscheduledToday(
      data.items,
      data.date,
    ).where((item) => !isOverdue(item, data.now)).toList();
    final undated = data.items
        .where(
          (i) =>
              i.type == ItemType.task &&
              !i.done &&
              i.dueAt == null &&
              i.startAt == null,
        )
        .length;
    final shown = {for (final i in unscheduled) i.id};
    final due = [
      for (final i in dueSoon(data.items, data.now))
        if (!shown.contains(i.id)) i,
    ];
    final overdue = due.where((item) => isOverdue(item, data.now)).toList();
    final upcoming = due.where((item) => !isOverdue(item, data.now)).toList();
    if (!data.hasScheduled && due.isEmpty && unscheduled.isEmpty) {
      final examples = [
        l10n.emptyExample1,
        l10n.emptyExample2,
        l10n.emptyExample3,
      ];
      return [
        EmptyState(
          message: l10n.emptyToday,
          // Tapping an example fills the input bar: teaches "just type it".
          action: Wrap(
            alignment: WrapAlignment.center,
            spacing: SelaSpacing.sm,
            runSpacing: SelaSpacing.sm,
            children: [
              for (final (i, example) in examples.indexed)
                ActionChip(
                  key: ValueKey('emptyExample-$i'),
                  label: Text(example),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: () =>
                      ref.read(inputPrefillProvider.notifier).request(example),
                ),
            ],
          ),
        ),
        _TaskCollectionLinks(undated: undated, hasUnscheduled: false),
      ];
    }
    return [
      DayTimeline(date: data.date, entries: data.entries, now: data.now),
      if (overdue.isNotEmpty) ...[
        SectionTitle(l10n.dueOverdue, key: const ValueKey('todayOverdueTitle')),
        DueSoonRow(items: overdue, now: data.now),
      ],
      if (upcoming.isNotEmpty) ...[
        SectionTitle(
          l10n.dueSoonTitle,
          key: const ValueKey('todayDueSoonTitle'),
        ),
        DueSoonRow(items: upcoming, now: data.now),
      ],
      _TaskCollectionLinks(
        undated: undated,
        hasUnscheduled: unscheduled.isNotEmpty,
      ),
      if (unscheduled.isNotEmpty) ...[UnscheduledList(items: unscheduled)],
    ];
  }
}

class _TaskCollectionLinks extends StatelessWidget {
  const _TaskCollectionLinks({
    required this.undated,
    required this.hasUnscheduled,
  });
  final int undated;
  final bool hasUnscheduled;
  @override
  Widget build(BuildContext context) {
    if (!hasUnscheduled && undated == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: SelaSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (hasUnscheduled)
                Expanded(
                  child: Text(
                    l10n.unscheduledTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                )
              else
                const Spacer(),
              TextButton(
                key: const ValueKey('todayAllTasks'),
                onPressed: () => context.go(AppRoutes.inbox),
                child: Text(l10n.inboxAllTasks),
              ),
            ],
          ),
          if (undated > 0)
            ListTile(
              key: const ValueKey('todayUndated'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.inboxNoDate),
              subtitle: Text(l10n.inboxUndatedSummary),
              trailing: Text(l10n.inboxView(undated)),
              onTap: () => context.go(AppRoutes.inboxUndated),
            ),
        ],
      ),
    );
  }
}

/// From this hour on, Today offers "Close the day".
const closeDayFromHour = 18;

/// "2 changes today" in stamp red, the first thing under the date.
class _ChangesLine extends StatelessWidget {
  const _ChangesLine({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: SelaSpacing.sm),
      child: Text(
        AppLocalizations.of(context).todayChanges(count),
        key: const ValueKey('todayChanges'),
        style: SelaType.display(21, color: SelaTokens.of(context).danger),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.now, required this.mood, this.week});

  final DateTime now;
  final SelaMood mood;
  final int? week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(settingsProvider).value?.name;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    final t = SelaTokens.of(context);
    final w = week;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          key: const ValueKey('todayToolbar'),
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  greetingFor(l10n, now, name: name),
                  style: text.labelLarge?.copyWith(color: t.inkMuted),
                ),
              ),
            ),
            // "Close the day" is offered from 18:00 (SPEC F10).
            IconButton(
              key: const ValueKey('todaySearch'),
              tooltip: l10n.searchTitle,
              icon: const Icon(Icons.search),
              onPressed: () => context.push('${AppRoutes.search}?from=today'),
            ),
            if (now.hour >= closeDayFromHour)
              IconButton(
                key: const ValueKey('closeDayButton'),
                tooltip: l10n.closeDayTitle,
                icon: const Icon(Icons.nights_stay_outlined),
                onPressed: () => showCloseDaySheet(context),
              ),

            PopupMenuButton<String>(
              key: const ValueKey('todayMenu'),
              tooltip: l10n.navigationMenu,
              position: PopupMenuPosition.under,
              color: t.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              menuPadding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              constraints: const BoxConstraints.tightFor(width: 230),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SelaRadii.block),
                side: BorderSide(color: t.line),
              ),
              onSelected: (route) => context.push(route),
              itemBuilder: (_) => [
                for (final (label, route, icon) in [
                  (
                    l10n.moreNotes,
                    AppRoutes.notes,
                    Icons.sticky_note_2_outlined,
                  ),
                  (l10n.tabSomeday, AppRoutes.someday, Icons.bookmark_border),
                  (
                    l10n.moreTimetable,
                    AppRoutes.timetable,
                    Icons.calendar_month_outlined,
                  ),
                  (l10n.moreRules, AppRoutes.rules, Icons.checklist_outlined),
                  (l10n.moreSettings, AppRoutes.settings, Icons.tune_outlined),
                ])
                  PopupMenuItem(
                    value: route,
                    height: 52,
                    padding: EdgeInsets.zero,
                    child: Container(
                      decoration: BoxDecoration(
                        border: route == AppRoutes.settings
                            ? null
                            : Border(bottom: BorderSide(color: t.line)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 52,
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              border: Border(right: BorderSide(color: t.line)),
                            ),
                            child: Icon(icon, size: 20, color: t.inkMuted),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              label,
                              style: SelaType.display(
                                18,
                                color: t.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: t.inkMuted,
                          ),
                          const SizedBox(width: SelaSpacing.sm),
                        ],
                      ),
                    ),
                  ),
              ],
              child: SizedBox(
                key: const ValueKey('todayHeaderMascot'),
                width: 48,
                height: 48,
                child: Center(
                  child: SelaMascot(
                    mood: mood,
                    size: SelaMascotSize.card,
                    animate: false,
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(
          DateFormat.MMMMd(locale).format(now),
          style: text.displaySmall?.copyWith(wordSpacing: 6),
        ),
        const SizedBox(height: 2),
        Text(
          w == null
              ? Fmt.weekday(context, now.weekday, short: false)
              : l10n.weekLabel(w, Fmt.weekday(context, now.weekday)),
          key: const ValueKey('weekLabel'),
          style: SelaType.display(
            18,
            color: t.inkMuted,
            weight: FontWeight.w600,
            tracking: 1,
          ),
        ),
      ],
    );
  }
}
