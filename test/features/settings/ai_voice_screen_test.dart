import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _openAiVoice(WidgetTester tester) async {
  await openTodayMenu(tester);
  await _settle(tester);
  await tester.ensureVisible(find.text('Settings'));
  await tester.pump();
  await tester.tap(find.text('Settings'));
  await _settle(tester);
  final tile = find.byKey(const ValueKey('settingsAiVoice'));
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(tile);
  await tester.pump();
  await tester.tap(tile);
  await _settle(tester);
}

void main() {
  testWidgets('without keys Sela reads typing herself and uses the phone', (
    tester,
  ) async {
    await pumpSelaApp(tester);
    await _openAiVoice(tester);

    expect(find.text('Sela reads it herself'), findsOneWidget);
    expect(find.text("Your phone's speech"), findsOneWidget);
    expect(find.text('Not set'), findsNWidgets(2));
  });

  testWidgets('adding a Gemini key turns the text AI on', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final keys = FakeAiKeyStore();
    await pumpSelaApp(tester, data: data, aiKeys: keys);
    await _openAiVoice(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('aiTextRow')));

    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('aiTextRow')));
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('engine-gemini')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('engine-gemini')));
    await _settle(tester);

    // Saving without a key is refused.
    await tester.ensureVisible(find.text('Save'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('Paste your key first.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('aiKeyField')),
      '  test-gemini-key ',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);

    expect(keys.keys['gemini'], 'test-gemini-key');
    final saved = await data.settings.load();
    expect(saved.textAi, const EngineChoice(TextAiProvider.gemini));
    expect(saved.toJson().toString(), isNot(contains('test-gemini-key')));
    expect(find.text('Sela + Gemini when unsure'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('a custom voice engine needs an address, not a key', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await _openAiVoice(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('aiVoiceRow')));

    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('aiVoiceRow')));
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('engine-custom')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('engine-custom')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('engine-custom')));
    await _settle(tester);

    await tester.enterText(find.byKey(const ValueKey('aiKeyUrl')), 'groq');
    await tester.ensureVisible(find.text('Save'));
    await tester.ensureVisible(find.text('Save'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(
      find.text(
        'Use HTTPS. Local HTTP is available only in debug builds; keys sent to another device require HTTPS. Leave credentials, query parameters and fragments out of the address.',
      ),
      findsOneWidget,
    );

    final preset = find.byKey(const ValueKey('aiPreset-Groq'));
    await tester.ensureVisible(preset);
    await tester.ensureVisible(preset);
    await tester.pump();
    await tester.tap(preset);
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.ensureVisible(find.text('Save'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);

    final saved = await data.settings.load();
    expect(saved.voiceAi?.provider, VoiceAiProvider.custom);
    expect(saved.voiceAi?.baseUrl, 'https://api.groq.com/openai/v1');
    expect(saved.voiceAi?.model, 'whisper-large-v3');
    expect(find.text('Phone speech as backup'), findsOneWidget);
  });

  testWidgets('a chosen engine whose key is gone asks for it again', (
    tester,
  ) async {
    await pumpSelaApp(
      tester,
      data: FakeData(
        settings: const AppSettings(
          onboardingDone: true,
          voiceAi: EngineChoice(VoiceAiProvider.elevenLabs),
        ),
      ),
    );
    await _openAiVoice(tester);

    expect(find.text('Needs a key'), findsOneWidget);
    expect(find.text("Your phone's speech"), findsOneWidget);
  });

  testWidgets('Test checks the typed key before it is saved', (tester) async {
    final seen = <String?>[];
    var status = 401;
    await pumpSelaApp(
      tester,
      aiTransport: (uri, headers, body) async {
        seen.add(headers['Authorization']);
        return AiHttpResponse(
          status,
          '{"choices":[{"message":{"content":"{\\"type\\":\\"task\\",\\"title\\":\\"x\\"}"}}]}',
        );
      },
    );
    await _openAiVoice(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('aiTextRow')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('aiTextRow')));
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('engine-openai')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('engine-openai')));
    await _settle(tester);

    await tester.enterText(find.byKey(const ValueKey('aiKeyField')), 'bad');
    await tester.ensureVisible(find.byKey(const ValueKey('aiKeyTest')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('aiKeyTest')));
    await _settle(tester);
    expect(find.text('Key was rejected'), findsOneWidget);

    status = 200;
    await tester.enterText(find.byKey(const ValueKey('aiKeyField')), 'good');
    await tester.ensureVisible(find.byKey(const ValueKey('aiKeyTest')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('aiKeyTest')));
    await _settle(tester);
    expect(find.text('Key works'), findsOneWidget);
    expect(seen, ['Bearer bad', 'Bearer good']);
  });

  testWidgets('a rejected key while typing shows up in Settings', (
    tester,
  ) async {
    final keys = FakeAiKeyStore()..keys['gemini'] = 'old-key';
    await pumpSelaApp(
      tester,
      aiKeys: keys,
      data: FakeData(
        settings: const AppSettings(
          onboardingDone: true,
          textAi: EngineChoice(TextAiProvider.gemini),
        ),
      ),
      aiTransport: (_, _, _) async => const AiHttpResponse(403, '{}'),
    );
    await _settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('smartInputField')),
      'blorp snorkel',
    );
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _settle(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.byKey(const ValueKey('previewClose')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('previewClose')));
    await _settle(tester);

    await _openAiVoice(tester);
    expect(find.text('Key invalid'), findsOneWidget);
    expect(find.text('Sela reads it herself'), findsOneWidget);
    expect(find.text('Gemini key was rejected'), findsOneWidget);
  });
}
