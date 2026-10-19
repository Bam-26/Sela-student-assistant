import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

void main() {
  test('settingsProvider loads defaults and persists edits', () async {
    final data = FakeData();
    final container = ProviderContainer(overrides: data.overrides);
    addTearDown(container.dispose);

    expect(await container.read(settingsProvider.future), const AppSettings());

    await container
        .read(settingsProvider.notifier)
        .edit((s) => s.copyWith(name: 'Bea', studyDays: {1, 2, 3, 4, 5, 6}));

    expect(container.read(settingsProvider).value?.name, 'Bea');
    final saved = await data.settings.load();
    expect(saved.name, 'Bea');
    expect(saved.studyDays, contains(DateTime.saturday));
  });

  testWidgets('Today greets the user by the saved name', (tester) async {
    final data = FakeData(
      settings: const AppSettings(name: 'Bea', onboardingDone: true),
    );
    await pumpSelaApp(tester, data: data);
    await tester.pump();
    expect(find.textContaining('Bea'), findsOneWidget);
  });
}
