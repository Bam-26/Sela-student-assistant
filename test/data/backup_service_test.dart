import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/repositories/schedule_repository.dart';
import 'package:sela/domain/services/backup_service.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/sample_data.dart';

Future<void> fill(FakeData data) async {
  await data.settings.save(Sample.settings());
  await data.rules.save(Sample.rules());
  await data.items.save(Sample.task());
  await data.items.save(Sample.note());
  await data.expenses.save(Sample.expense());
  await data.schedule.replaceAll(
    ScheduleSnapshot(
      semesters: [Sample.semester()],
      courses: [Sample.course()],
      sessions: [Sample.session()],
      exceptions: [Sample.exception()],
    ),
  );
  await data.feedback.add(Sample.feedback());
}

void main() {
  final clock = FakeClock(DateTime(2026, 10, 20, 21));

  test('export → import into empty store → identical data', () async {
    final source = FakeData();
    await fill(source);
    final json = await source.backupService(clock).exportJson();

    final target = FakeData();
    await target.backupService(clock).importJson(json);

    expect(await target.settings.load(), await source.settings.load());
    expect(await target.rules.load(), await source.rules.load());
    expect(await target.items.getAll(), await source.items.getAll());
    expect(await target.expenses.getAll(), await source.expenses.getAll());
    final a = await source.schedule.snapshot();
    final b = await target.schedule.snapshot();
    expect(b.semesters, a.semesters);
    expect(b.courses, a.courses);
    expect(b.sessions, a.sessions);
    expect(b.exceptions, a.exceptions);
    expect(await target.feedback.getAll(), await source.feedback.getAll());

    // Re-exporting the imported data gives the same document.
    expect(await target.backupService(clock).exportJson(), json);
  });

  test('import replaces existing data (not merge)', () async {
    final source = FakeData();
    await source.items.save(Sample.note(id: 'from-backup'));
    final json = await source.backupService(clock).exportJson();

    final target = FakeData();
    await fill(target);
    await target.backupService(clock).importJson(json);

    expect((await target.items.getAll()).map((i) => i.id), ['from-backup']);
    expect(await target.expenses.getAll(), isEmpty);
    expect(await target.rules.load(), isNull);
    expect((await target.schedule.snapshot()).courses, isEmpty);
    expect(await target.feedback.getAll(), isEmpty);
  });

  test('document is tagged with format and version', () async {
    final json = await FakeData().backupService(clock).exportJson();
    final map = jsonDecode(json) as Map<String, Object?>;
    expect(map['format'], 'sela-backup');
    expect(map['version'], 1);
    expect(map['exportedAt'], clock.now().toUtc().toIso8601String());
  });

  test('invalid input throws and leaves data untouched', () async {
    final target = FakeData();
    await fill(target);
    final service = target.backupService(clock);
    final before = await service.exportJson();

    for (final bad in [
      'not json',
      '[]',
      '{"format":"other"}',
      '{"format":"sela-backup","version":99}',
      '{"format":"sela-backup","version":1,"items":[{"id":1}]}',
    ]) {
      await expectLater(
        service.importJson(bad),
        throwsA(isA<BackupFormatException>()),
        reason: bad,
      );
    }
    expect(await service.exportJson(), before);
  });
}
