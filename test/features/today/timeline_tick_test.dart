import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/today/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/sample_data.dart';

/// Which views follow the minute tick (polish-3 performance pass).
void main() {
  const monday = LocalDate(2026, 10, 19);
  final tuesday = monday.addDays(1);

  Future<(ProviderContainer, FakeClock)> start(WidgetTester tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.schedule.saveSemester(Sample.semester());
    await data.schedule.saveCourse(Sample.course());
    final clock = FakeClock(DateTime(2026, 10, 19, 23, 58));
    final container = ProviderContainer(
      overrides: [...data.overrides, clockProvider.overrideWithValue(clock)],
    );
    container
      ..listen(dayTimelineProvider(monday), (_, _) {})
      ..listen(dayTimelineProvider(tuesday), (_, _) {});
    await tester.pump(const Duration(milliseconds: 10));
    expect(container.read(dayTimelineProvider(monday)).hasValue, isTrue);
    return (container, clock);
  }

  testWidgets('only today\'s timeline follows the minute tick', (tester) async {
    final (container, clock) = await start(tester);
    final todays = <DateTime>[];
    final tomorrows = <DateTime>[];
    container
      ..listen(
        dayTimelineProvider(monday),
        (_, next) => todays.add(next.requireValue.now),
      )
      ..listen(
        dayTimelineProvider(tuesday),
        (_, next) => tomorrows.add(next.requireValue.now),
      );
    final days = <LocalDate>[];
    container.listen(todayProvider, (_, next) => days.add(next));

    clock.set(DateTime(2026, 10, 19, 23, 59));
    await tester.pump(const Duration(minutes: 1));
    expect(todays, [DateTime(2026, 10, 19, 23, 59)]);
    expect(tomorrows, isEmpty);
    expect(days, isEmpty);

    // Midnight: the date changes, so both recompute.
    clock.set(DateTime(2026, 10, 20));
    await tester.pump(const Duration(minutes: 1));
    expect(days, [tuesday]);
    expect(tomorrows, [DateTime(2026, 10, 20)]);
    expect(container.read(dayTimelineProvider(tuesday)).value!.isToday, isTrue);
    container.dispose(); // cancels the pending tick timer
  });

  testWidgets('scheduled entries are cached across ticks', (tester) async {
    final (container, clock) = await start(tester);
    final source = container.read(scheduleSourceProvider).requireValue;
    final entries = source.entriesOn(monday);

    clock.set(DateTime(2026, 10, 19, 23, 59));
    await tester.pump(const Duration(minutes: 1));
    final after = container.read(scheduleSourceProvider).requireValue;
    expect(identical(after, source), isTrue);
    expect(identical(after.entriesOn(monday), entries), isTrue);
    expect(after.busyOn(monday), [
      for (final e in entries)
        if (e.isBusy) e.range,
    ]);
    container.dispose();
  });
}
