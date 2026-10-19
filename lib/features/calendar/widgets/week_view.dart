import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../domain/engines/month_grid.dart';
import '../../../domain/entities/time_types.dart';
import 'calendar_paging.dart';
import 'week_page.dart';

/// Horizontally swipeable weeks. Shows the week of [focus]; reports the
/// Monday of the week swiped to through [onFocusChanged].
class WeekView extends ConsumerStatefulWidget {
  const WeekView({
    super.key,
    required this.focus,
    required this.allDays,
    required this.onFocusChanged,
  });

  final LocalDate focus;

  /// Show all 7 days instead of only the study days.
  final bool allDays;
  final ValueChanged<LocalDate> onFocusChanged;

  @override
  ConsumerState<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends ConsumerState<WeekView> {
  late final PageController _controller = PageController(
    initialPage: weekIndex(widget.focus),
  );

  @override
  void didUpdateWidget(WeekView old) {
    super.didUpdateWidget(old);
    if (old.focus != widget.focus) {
      goToPage(context, _controller, weekIndex(widget.focus));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studyDays = ref.watch(
      settingsProvider.select((s) => s.value?.studyDays),
    );
    final days = [
      for (var d = 1; d <= 7; d++)
        if (widget.allDays ||
            studyDays == null ||
            studyDays.isEmpty ||
            studyDays.contains(d))
          d,
    ];
    return PageView.builder(
      key: const ValueKey('weekPager'),
      controller: _controller,
      onPageChanged: (i) => widget.onFocusChanged(mondayOfIndex(i)),
      itemBuilder: (context, i) =>
          WeekPage(monday: mondayOfIndex(i), weekdays: days),
    );
  }
}
