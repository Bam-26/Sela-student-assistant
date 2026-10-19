import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';

import '../helpers/fake_clock.dart';

void main() {
  testWidgets('nowProvider ticks at the next minute boundary', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 19, 9, 0, 30));
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    final seen = <DateTime>[];
    container.listen(nowProvider, (_, next) => seen.add(next));
    expect(container.read(nowProvider), DateTime(2026, 10, 19, 9, 0, 30));

    clock.set(DateTime(2026, 10, 19, 9, 1));
    await tester.pump(const Duration(seconds: 29));
    expect(seen, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(seen, [DateTime(2026, 10, 19, 9, 1)]);

    clock.set(DateTime(2026, 10, 19, 9, 2));
    await tester.pump(const Duration(seconds: 60));
    expect(seen.last, DateTime(2026, 10, 19, 9, 2));
    container.dispose(); // cancels the pending tick timer
  });
}
