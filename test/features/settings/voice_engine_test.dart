import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await _settle(tester);
}

Future<void> _openVoiceKey(
  WidgetTester tester, {
  String provider = 'elevenLabs',
}) async {
  await openTodayMenu(tester);
  await _settle(tester);
  await tester.tap(find.text('Settings'));
  await _settle(tester);
  await tester.scrollUntilVisible(
    find.byKey(const ValueKey('settingsAiVoice')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await _tap(tester, 'settingsAiVoice');
  await _tap(tester, 'aiVoiceRow');
  await _tap(tester, 'engine-$provider');
}

void main() {
  testWidgets(
    'voice Test uses a draft key, shows its transcript and saves nothing',
    (tester) async {
      final keys = FakeAiKeyStore();
      final recorder = FakeAudioRecorder();
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      var requests = 0;
      await pumpSelaApp(
        tester,
        data: data,
        aiKeys: keys,
        recorder: recorder,
        aiUpload: (_, headers, _, _) async {
          requests++;
          expect(headers['xi-api-key'], 'draft-key');
          return const AiHttpResponse(200, '{"text":"besok jam tujuh"}');
        },
      );
      await _openVoiceKey(tester);
      await tester.enterText(
        find.byKey(const ValueKey('aiKeyField')),
        'draft-key',
      );
      await _tap(tester, 'aiKeyTest');
      expect(recorder.recording, isTrue);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('editorSave')))
            .onPressed,
        isNull,
      );
      await _tap(tester, 'voiceTestStop');
      expect(find.text('besok jam tujuh'), findsOneWidget);
      expect(requests, 1);
      expect(keys.keys, isEmpty);
      expect(await data.items.getAll(), isEmpty);
      expect((await data.settings.load()).voiceAi, isNull);
    },
  );

  testWidgets('closing the Test recorder discards the unsent clip', (
    tester,
  ) async {
    final recorder = FakeAudioRecorder();
    var requests = 0;
    await pumpSelaApp(
      tester,
      recorder: recorder,
      aiUpload: (_, _, _, _) async {
        requests++;
        return const AiHttpResponse(200, '{"text":"unexpected"}');
      },
    );
    await _openVoiceKey(tester);
    await tester.enterText(
      find.byKey(const ValueKey('aiKeyField')),
      'draft-key',
    );
    await _tap(tester, 'aiKeyTest');
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    expect(recorder.recording, isFalse);
    expect(requests, 0);
    await tester.pump(const Duration(seconds: 6));
    expect(requests, 0);
  });

  testWidgets('custom voice requires a model before saving or recording', (
    tester,
  ) async {
    final recorder = FakeAudioRecorder();
    await pumpSelaApp(tester, recorder: recorder);
    await _openVoiceKey(tester, provider: 'custom');
    await tester.enterText(
      find.byKey(const ValueKey('aiKeyUrl')),
      'https://example.com/v1',
    );
    await _tap(tester, 'aiKeyTest');
    expect(
      find.text('Enter the transcription model for this address.'),
      findsOneWidget,
    );
    expect(recorder.recording, isFalse);
  });

  testWidgets(
    'a used-up draft key stays a failed test rather than a saved choice',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await pumpSelaApp(
        tester,
        data: data,
        aiUpload: (_, _, _, _) async =>
            const AiHttpResponse(401, '{"detail":{"status":"quota_exceeded"}}'),
      );
      await _openVoiceKey(tester);
      await tester.enterText(
        find.byKey(const ValueKey('aiKeyField')),
        'draft-key',
      );
      await _tap(tester, 'aiKeyTest');
      await _tap(tester, 'voiceTestStop');
      expect(find.text('Quota used up'), findsOneWidget);
      expect((await data.settings.load()).voiceAi, isNull);
    },
  );
}
