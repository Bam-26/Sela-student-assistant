import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/academic_week.dart';
import '../../../domain/entities/time_types.dart';
import '../../schedule/providers.dart';
import '../widgets/calendar_paging.dart';
import '../widgets/month_view.dart';
import '../widgets/week_view.dart';

enum CalendarMode { week, month }

/// Calendar tab (SPEC F3): our own week and month views, a Week | Month
/// toggle, a "Today" chip and (week view) an "All days" toggle. The header
/// shows the month/year and academic week of what is on screen.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarMode _mode = CalendarMode.week;
  bool _allDays = false;

  /// A date inside the shown week / month (null = today).
  LocalDate? _focus;

  void _setMode(CalendarMode mode, LocalDate today) {
    final focus = _focus ?? today;
    setState(() {
      _mode = mode;
      // Week → month keeps the month most of the week is in (its Thursday);
      // month → week shows today's week if today is in that month, else the 1st.
      _focus = mode == CalendarMode.month
          ? focus.mondayOfWeek.addDays(3)
          : (today.year == focus.year && today.month == focus.month
                ? today
                : LocalDate(focus.year, focus.month, 1));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = LocalDate.fromDateTime(ref.watch(nowProvider));
    final focus = _focus ?? today;
    final view = switch (_mode) {
      CalendarMode.week => WeekView(
        key: const ValueKey('weekView'),
        focus: focus,
        allDays: _allDays,
        onFocusChanged: (d) => setState(() => _focus = d),
      ),
      CalendarMode.month => MonthView(
        key: const ValueKey('monthView'),
        focus: focus,
        onFocusChanged: (d) => setState(() => _focus = d),
      ),
    };
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              mode: _mode,
              focus: focus,
              onToday: () => setState(() => _focus = today),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.lg,
                SelaSpacing.sm,
                SelaSpacing.lg,
                SelaSpacing.md,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SelaSpacing.sm,
                runSpacing: SelaSpacing.sm,
                children: [
                  SegmentedButton<CalendarMode>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    segments: [
                      ButtonSegment(
                        value: CalendarMode.week,
                        label: Text(l10n.calendarWeekMode),
                      ),
                      ButtonSegment(
                        value: CalendarMode.month,
                        label: Text(l10n.calendarMonthMode),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => _setMode(s.first, today),
                  ),
                  if (_mode == CalendarMode.week)
                    FilterChip(
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      key: const ValueKey('allDaysChip'),
                      label: Text(l10n.calendarAllDays),
                      selected: _allDays,
                      onSelected: (v) => setState(() => _allDays = v),
                    ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: calendarMotion(context, 220),
                child: view,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.mode,
    required this.focus,
    required this.onToday,
  });

  final CalendarMode mode;
  final LocalDate focus;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final semester = ref.watch(activeSemesterProvider).value;
    // The week's Thursday decides its month (a week spanning two months
    // belongs to the one holding most of its days).
    final monthDate = mode == CalendarMode.week
        ? focus.mondayOfWeek.addDays(3)
        : focus;
    String? weekText;
    if (semester != null) {
      final day = mode == CalendarMode.week ? focus.mondayOfWeek : focus;
      final week = academicWeek(day, semester);
      final index = calendarWeekIndex(day, semester);
      if (week != null) {
        weekText = l10n.calendarWeekNumber(week);
      } else if (index != null && semester.breakWeeks.contains(index)) {
        weekText = l10n.calendarBreakWeek;
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.xl,
        SelaSpacing.xl,
        SelaSpacing.xl,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.yMMMM(locale).format(monthDate.toDateTime()),
                  key: const ValueKey('calendarTitle'),
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (weekText != null)
                  Text(
                    weekText,
                    key: const ValueKey('calendarWeekLabel'),
                    style: text.labelLarge?.copyWith(color: t.brand),
                  ),
              ],
            ),
          ),
          ActionChip(
            key: const ValueKey('todayChip'),
            avatar: Icon(Icons.today_outlined, size: 18, color: t.brand),
            label: Text(l10n.calendarToday),
            backgroundColor: t.brandSoft,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            onPressed: onToday,
          ),
        ],
      ),
    );
  }
}
