import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

final _mic = find.byKey(const ValueKey('inputMic'));
final _send = find.byKey(const ValueKey('inputSend'));
final _field = find.byKey(const ValueKey('smartInputField'));
final _card = find.byKey(const ValueKey('previewCard'));

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('spoken words go to the preview and are never auto-saved', (
    tester,
  ) async {
    final voice = FakeVoiceInput();
    final data = FakeData(
      settings: const AppSettings(onboardingDone: true, voiceLocale: 'id_ID'),
    );
    await pumpSelaApp(
      tester,
      data: data,
      voice: voice,
      clock: FakeClock(DateTime(2026, 10, 19, 10)),
    );
    await _settle(tester);
    expect(_mic, findsOneWidget);
    expect(_send, findsNothing);

    await tester.tap(_mic);
    await tester.pump();
    expect(voice.listening, isTrue);
    expect(voice.localeId, 'id_ID');
    expect(find.text('Listening…'), findsOneWidget);

    voice.say('meeting 10-12');
    await tester.pump();
    expect(tester.widget<TextField>(_field).controller!.text, 'meeting 10-12');

    // A line Sela is sure about would be saved on Enter; spoken, it waits.
    voice.say('meeting 10-12 sabtu @library', isFinal: true);
    voice.finish();
    await _settle(tester);
    expect(voice.listening, isFalse);
    expect(_card, findsOneWidget);
    expect(await data.items.getAll(), isEmpty);
    expect(_send, findsOneWidget);
    expect(_mic, findsNothing);

    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await _settle(tester);
    expect((await data.items.getAll()).single.title, 'meeting');
    expect(_mic, findsOneWidget);
  });

  testWidgets('tapping the mic again stops listening', (tester) async {
    final voice = FakeVoiceInput();
    await pumpSelaApp(tester, voice: voice);
    await _settle(tester);

    await tester.tap(_mic);
    await tester.pump();
    expect(find.byTooltip('Stop listening'), findsOneWidget);
    await tester.tap(_mic);
    await tester.pump();
    expect(voice.stops, 1);
    expect(find.byTooltip('Speak'), findsOneWidget);
  });

  testWidgets('no microphone: Sela says so and stays usable', (tester) async {
    await pumpSelaApp(tester, voice: FakeVoiceInput(canStart: false));
    await _settle(tester);

    await tester.tap(_mic);
    await _settle(tester);
    expect(find.textContaining("Sela can't hear you."), findsOneWidget);
    expect(find.byTooltip('Speak'), findsOneWidget);
  });
}
