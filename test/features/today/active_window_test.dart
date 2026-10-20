import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/engines/timeline_builder.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/today/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';

/// Active hours that end after midnight (polish-5 bug fix).
void main() {
  testWidgets('an end before the start still gives free time until midnight', (
    tester,
  ) async {
    const date = LocalDate(2026, 10, 24); // Saturday, no classes
    final data = FakeData(
      settings: const AppSettings(
        onboardingDone: true,
        activeStartMinutes: 9 * 60,
        activeEndMinutes: 60, // 01:00, past midnight
      ),
    );
    final container = ProviderContainer(
      overrides: [
        ...data.overrides,
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 10, 24, 8))),
      ],
    );
    container.listen(dayTimelineProvider(date), (_, _) {});
    await tester.pump(const Duration(milliseconds: 10));

    final free = container
        .read(dayTimelineProvider(date))
        .requireValue
        .entries
        .where((e) => e.kind == TimelineEntryKind.freeSlot)
        .toList();
    expect(free, hasLength(1));
    expect(free.single.startMinutes, 9 * 60);
    expect(free.single.endMinutes, 24 * 60);
    container.dispose(); // cancels the pending tick timer
  });
}
