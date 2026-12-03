import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/services/backup_service.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/sample_data.dart';

void main() {
  final clock = FakeClock(DateTime(2026, 12, 3, 20));

  Item repeatingEvent({DateTime? startAt}) => Item(
    id: 'standup',
    type: ItemType.event,
    title: 'Standup',
    startAt: startAt,
    endAt: startAt?.add(const Duration(minutes: 30)),
    repeat: const TaskRepeat(
      kind: RepeatKind.weekly,
      anchor: LocalDate(2026, 12, 7),
      weekdays: [1],
    ),
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );

  test('a backup with a repeating event restores', () async {
    final source = FakeData();
    final event = repeatingEvent(startAt: DateTime(2026, 12, 7, 9));
    await source.items.save(event);
    await source.items.save(Sample.task());
    final json = await source.backupService(clock).exportJson();

    final target = FakeData();
    await target.items.save(Sample.note(id: 'old'));
    await target.backupService(clock).importJson(json);

    expect(await target.items.getAll(), await source.items.getAll());
    expect(await target.backupService(clock).exportJson(), json);
  });

  test('a repeating event without a start is still rejected', () async {
    final data = FakeData();
    await data.items.save(Sample.note(id: 'keep'));
    final service = data.backupService(clock);
    final raw = jsonDecode(await service.exportJson()) as Map<String, dynamic>;
    raw['items'] = [repeatingEvent().toJson()];

    await expectLater(
      service.importJson(jsonEncode(raw)),
      throwsA(isA<BackupFormatException>()),
    );
    expect((await data.items.getAll()).map((i) => i.id), ['keep']);
  });

  test('header-only or partial files never replace local data', () async {
    final data = FakeData();
    await data.settings.save(Sample.settings());
    await data.items.save(Sample.task());
    await data.expenses.save(Sample.expense());
    final service = data.backupService(clock);
    final before = await service.exportJson();
    final full = jsonDecode(before) as Map<String, dynamic>;

    final partials = <Map<String, Object?>>[
      {'format': 'sela-backup', 'version': 1},
      for (final key in [
        'settings',
        'rules',
        'items',
        'expenses',
        'semesters',
        'courses',
        'sessions',
        'exceptions',
        'suggestionFeedback',
      ])
        {...full}..remove(key),
      {...full, 'items': null},
      {...full, 'settings': null},
      {...full, 'expenses': <String, Object?>{}},
    ];
    for (final partial in partials) {
      await expectLater(
        service.importJson(jsonEncode(partial)),
        throwsA(isA<BackupFormatException>()),
        reason: partial.keys.join(','),
      );
      expect(await service.exportJson(), before);
    }
  });

  test('an empty but complete backup still restores', () async {
    final json = await FakeData().backupService(clock).exportJson();
    final target = FakeData();
    await target.items.save(Sample.task());

    await target.backupService(clock).importJson(json);

    expect(await target.items.getAll(), isEmpty);
  });
}
