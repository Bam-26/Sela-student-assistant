import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/entities/work_session.dart';
import 'package:sela/domain/services/backup_service.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/sample_data.dart';

void main() {
  final clock = FakeClock(DateTime(2026, 11, 17));
  test(
    'duplicate ids and invalid ranges fail before any data is replaced',
    () async {
      final data = FakeData();
      final original = Sample.task();
      await data.items.save(original);
      final service = data.backupService(clock);
      final valid =
          jsonDecode(await service.exportJson()) as Map<String, dynamic>;
      for (final patch in <Map<String, Object?>>[
        {'version': -1},
        {
          'items': [
            {
              ...original.toJson(),
              'link': 'intent://untrusted/#Intent;scheme=app;end',
            },
          ],
        },
        {
          'items': [
            {...original.toJson(), 'link': 'file:///private/document'},
          ],
        },
        {
          'items': [original.toJson(), original.toJson()],
        },
        {
          'settings': {'activeStartMinutes': -5},
        },
        {
          'rules': {
            'markdown': List.filled(2002, 'line').join('\n'),
            'updatedAt': 1,
          },
        },
        {
          'suggestionFeedback': [
            {...Sample.feedback().toJson(), 'slotStartMinutes': 1441},
          ],
        },
        {
          'items': [
            {
              ...original.toJson(),
              'repeat': {
                'kind': 'weekly',
                'anchor': '2026-11-17',
                'weekdays': [],
                'interval': 0,
              },
            },
          ],
        },
      ]) {
        await expectLater(
          service.importJson(jsonEncode({...valid, ...patch})),
          throwsA(isA<BackupFormatException>()),
        );
        expect(await data.items.getAll(), [original]);
      }
    },
  );

  test('work sessions round-trip; malformed or duplicate sessions cannot replace data', () async {
    final data = FakeData();
    final session = WorkSession(
      id: 'work',
      startAt: DateTime(2026, 11, 17, 14),
      endAt: DateTime(2026, 11, 17, 16),
    );
    final original = Sample.task().normalizeSchedule().copyWith(
      workSessions: [session],
    );
    await data.items.save(original);
    final service = data.backupService(clock);
    final raw = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    await service.importJson(jsonEncode(raw));
    expect(await data.items.getAll(), [original]);
    for (final sessions in [
      [session.toJson(), session.toJson()],
      [
        {...session.toJson(), 'endAt': session.startAt.toIso8601String()},
      ],
      [
        {...session.toJson(), 'id': ''},
      ],
    ]) {
      final bad = {
        ...raw,
        'items': [
          {...original.toJson(), 'workSessions': sessions},
        ],
      };
      await expectLater(
        service.importJson(jsonEncode(bad)),
        throwsA(isA<BackupFormatException>()),
      );
      expect(await data.items.getAll(), [original]);
    }
  });

  test(
    'restoring planning data cannot change this device AI endpoint or consent',
    () async {
      final data = FakeData();
      final local = Sample.settings().copyWith(
        aiEnabled: false,
        textAi: const EngineChoice(TextAiProvider.gemini),
      );
      await data.settings.save(local);
      final service = data.backupService(clock);
      final raw =
          jsonDecode(await service.exportJson()) as Map<String, dynamic>;
      raw['settings'] = {
        ...local.toJson(),
        'aiEnabled': true,
        'textAi': const EngineChoice(
          TextAiProvider.custom,
          baseUrl: 'https://untrusted.example/v1',
          model: 'x',
        ).toJson(),
        'voiceAi': const EngineChoice(
          VoiceAiProvider.custom,
          baseUrl: 'https://untrusted.example/v1',
          model: 'x',
        ).toJson(),
      };
      await service.importJson(jsonEncode(raw));
      final settings = await data.settings.load();
      expect(settings.textAi, local.textAi);
      expect(settings.voiceAi, isNull);
      expect(settings.aiEnabled, isFalse);
    },
  );
}
