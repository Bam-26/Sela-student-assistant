import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../today/providers.dart';
import '../../today/widgets/day_timeline.dart';
import '../../today/widgets/today_sections.dart';
import '../widgets/date_header.dart';

/// The Day page (`/day/yyyy-mm-dd`): one date's timeline with a Today-style
/// header, plus the tasks due that day without a set time.
class DayScreen extends ConsumerWidget {
  const DayScreen({super.key, this.date});

  /// Null = today.
  final LocalDate? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(nowProvider);
    final day = date ?? LocalDate.fromDateTime(now);
    final data = ref.watch(dayTimelineProvider(day));
    final t = SelaTokens.of(context);
    final unscheduled = data.value == null
        ? const <Item>[]
        : unscheduledToday(data.value!.items, day);
    return Scaffold(
      appBar: AppBar(),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.emptyTodayAction,
        onPressed: () => showItemEditor(context, date: day),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.lg,
          SelaSpacing.sm,
          SelaSpacing.lg,
          96,
        ),
        children: [
          DateHeader(
            date: day,
            mood: SelaMood.forTime(now),
            week: data.value?.academicWeek,
          ),
          const SizedBox(height: SelaSpacing.xl),
          if (data.value case final d?) ...[
            if (!d.hasScheduled && unscheduled.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: SelaSpacing.lg),
                child: Text(
                  l10n.dayNothingPlanned,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: t.inkMuted),
                ),
              ),
            DayTimeline(date: d.date, entries: d.entries, now: d.now),
            if (unscheduled.isNotEmpty) ...[
              SectionTitle(l10n.dayDueTitle),
              UnscheduledList(items: unscheduled),
            ],
          ] else if (data.hasError)
            ErrorState(onRetry: () => retryScheduleSource(ref))
          else
            const LoadingState(),
        ],
      ),
    );
  }
}
