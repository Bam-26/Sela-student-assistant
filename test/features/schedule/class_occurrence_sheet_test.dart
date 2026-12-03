import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/engines/class_occurrence.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/schedule/widgets/class_occurrence_sheet.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

ClassOccurrence _occ({
  OccurrenceStatus status = OccurrenceStatus.normal,
  ClassException? exception,
}) => ClassOccurrence(
  course: Sample.course(),
  session: Sample.session(),
  date: const LocalDate(2026, 10, 19),
  startMinutes: 8 * 60,
  endMinutes: 10 * 60,
  venue: 'A4#111',
  status: status,
  exception: exception,
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _open(
  WidgetTester tester,
  FakeData data,
  ClassOccurrence occurrence,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...data.overrides,
        idGeneratorProvider.overrideWithValue(() => 'exc-new'),
      ],
      child: localizedTestApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showClassOccurrenceSheet(context, occurrence),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settle(tester);
}

void main() {
  testWidgets('cancel this week writes a cancelled exception', (tester) async {
    final data = FakeData();
    await _open(tester, data, _occ());
    // The sheet opens with the class's own ticket, then the actions.
    expect(find.text('Data Mining'), findsOneWidget);
    expect(find.textContaining('A4#111 · SWE403'), findsOneWidget);
    expect(find.textContaining('This week only'), findsOneWidget);
    expect(find.textContaining('No class on'), findsOneWidget);
    expect(find.text('Pick another day or time'), findsOneWidget);
    expect(find.text('Undo change'), findsNothing);
    await tester.tap(find.text('Cancel this week'));
    await _settle(tester);

    final e = (await data.schedule.getExceptions()).single;
    expect(e.id, 'exc-new');
    expect(e.kind, ClassExceptionKind.cancelled);
    expect(e.sessionId, 'session-1');
    expect(e.date, const LocalDate(2026, 10, 19));
    expect(find.text('Cancel this week'), findsNothing); // sheet closed
  });

  testWidgets('change room writes a venueChanged exception', (tester) async {
    final data = FakeData();
    await _open(tester, data, _occ());
    await tester.tap(find.text('Change room this week…'));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('roomField')), 'B2-101');
    await tester.tap(find.byKey(const ValueKey('roomSave')));
    await _settle(tester);

    final e = (await data.schedule.getExceptions()).single;
    expect(e.kind, ClassExceptionKind.venueChanged);
    expect(e.newVenue, 'B2-101');
  });

  testWidgets('move this week writes a rescheduled exception', (tester) async {
    final data = FakeData();
    await _open(tester, data, _occ());
    await tester.tap(find.text('Move this week…'));
    await _settle(tester);
    expect(find.text('Move this class'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('slotVenue')), 'C1-01');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await _settle(tester);

    final e = (await data.schedule.getExceptions()).single;
    expect(e.kind, ClassExceptionKind.rescheduled);
    expect(e.newDate, const LocalDate(2026, 10, 19));
    expect((e.newStartMinutes, e.newEndMinutes), (480, 600));
    expect(e.newVenue, 'C1-01');
  });

  testWidgets('undo deletes the existing exception', (tester) async {
    final data = FakeData();
    final existing = Sample.exception();
    await data.schedule.saveException(existing);
    await _open(
      tester,
      data,
      _occ(status: OccurrenceStatus.movedAway, exception: existing),
    );
    expect(find.text('Cancel this week'), findsNothing);
    expect(find.text('Back to the usual timetable'), findsOneWidget);
    await tester.tap(find.text('Undo change'));
    await _settle(tester);
    expect(await data.schedule.getExceptions(), isEmpty);
  });
}
