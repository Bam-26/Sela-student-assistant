import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

final _mic = find.byKey(const ValueKey('inputMic'));
final _field = find.byKey(const ValueKey('smartInputField'));

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

FakeData _withElevenLabs() => FakeData(
  settings: const AppSettings(
    onboardingDone: true,
    voiceAi: EngineChoice(VoiceAiProvider.elevenLabs),
  ),
);

FakeAiKeyStore _keys() => FakeAiKeyStore()..keys['elevenlabs'] = 'e-key';

Future<AiHttpResponse> _noQuota(Uri _, Map<String, String> _) async =>
    const AiHttpResponse(403, '{}');

Future<void> _openAiVoice(WidgetTester tester) async {
  await openTodayMenu(tester);
  await _settle(tester);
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
  testWidgets(
    'leaving Today cancels an unsent recording even though the tab stays alive',
    (tester) async {
      final recorder = FakeAudioRecorder();
      var uploads = 0;
      await pumpSelaApp(
        tester,
        data: _withElevenLabs(),
        aiKeys: _keys(),
        recorder: recorder,
        aiGet: _noQuota,
        aiUpload: (_, _, _, _) async {
          uploads++;
          return const AiHttpResponse(200, '{"text":"unexpected"}');
        },
      );
      await _settle(tester);
      await tester.tap(_mic);
      await _settle(tester);
      expect(recorder.recording, isTrue);
      await tester.tap(find.text('Calendar'));
      await _settle(tester);
      expect(recorder.recording, isFalse);
      await tester.pump(const Duration(seconds: 31));
      expect(uploads, 0);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Today'));
      await _settle(tester);
      expect(find.byTooltip('Speak'), findsOneWidget);
    },
  );

  testWidgets('ElevenLabs: record, tap stop, the words reach the preview', (
    tester,
  ) async {
    final data = _withElevenLabs();
    final recorder = FakeAudioRecorder();
    final phone = FakeVoiceInput();
    await pumpSelaApp(
      tester,
      data: data,
      aiKeys: _keys(),
      recorder: recorder,
      voice: phone,
      aiGet: _noQuota,
      aiUpload: (uri, headers, fields, wav) async {
        expect(headers['xi-api-key'], 'e-key');
        return const AiHttpResponse(200, '{"text":"beli susu besok"}');
      },
    );
    await _settle(tester);

    await tester.tap(_mic);
    await tester.pump();
    expect(recorder.recording, isTrue);
    expect(phone.listening, isFalse);
    expect(find.text('Listening… tap stop when done'), findsOneWidget);

    await tester.tap(_mic);
    await _settle(tester);
    expect(recorder.recording, isFalse);
    expect(
      tester.widget<TextField>(_field).controller!.text,
      'beli susu besok',
    );
    expect(find.byKey(const ValueKey('previewCard')), findsOneWidget);
    expect(await data.items.getAll(), isEmpty, reason: 'never auto-saved');
  });

  testWidgets('a used-up quota: say it again, then the phone listens', (
    tester,
  ) async {
    final phone = FakeVoiceInput();
    await pumpSelaApp(
      tester,
      data: _withElevenLabs(),
      aiKeys: _keys(),
      voice: phone,
      aiGet: _noQuota,
      aiUpload: (_, _, _, _) async =>
          const AiHttpResponse(401, '{"detail":{"status":"quota_exceeded"}}'),
    );
    await _settle(tester);

    await tester.tap(_mic);
    await tester.pump();
    await tester.tap(_mic);
    await _settle(tester);
    expect(find.text("Didn't catch that. Say it again?"), findsOneWidget);
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);

    // The next try goes to the phone's recognizer.
    await tester.tap(_mic);
    await tester.pump();
    expect(phone.listening, isTrue);
    expect(find.text('Listening…'), findsOneWidget);
    phone.finish();
    await _settle(tester);

    await _openAiVoice(tester);
    expect(find.text('Used up'), findsOneWidget);
    expect(find.text("Your phone's speech"), findsOneWidget);
    expect(find.text('ElevenLabs is used up for now'), findsOneWidget);
  });

  testWidgets('Settings shows the credits left from the account', (
    tester,
  ) async {
    await pumpSelaApp(
      tester,
      data: _withElevenLabs(),
      aiKeys: _keys(),
      aiGet: (uri, headers) async {
        expect(uri.path, '/v1/user/subscription');
        expect(headers, {'xi-api-key': 'e-key'});
        return const AiHttpResponse(
          200,
          '{"tier":"free","character_count":7200,"character_limit":10000,'
          '"next_character_count_reset_unix":1796083200}',
        );
      },
    );
    await _openAiVoice(tester);
    await _settle(tester);

    expect(find.byKey(const ValueKey('voiceQuota')), findsOneWidget);
    expect(find.textContaining('2,800 credits left'), findsOneWidget);
    // No per-minute figure until Sela has measured one clip.
    expect(find.textContaining('min left'), findsNothing);
    expect(find.text('Active'), findsOneWidget);
  });
}
