import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/schedule/providers.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  const day = LocalDate(2026, 12, 3);
  const cancelled = ClassException(
    id: 'x1',
    courseId: 'c1',
    date: day,
    kind: ClassExceptionKind.cancelled,
  );
  const roomChange = ClassException(
    id: 'x1',
    courseId: 'c1',
    date: day,
    kind: ClassExceptionKind.venueChanged,
    newVenue: 'B2',
  );

  late FakeScheduleRepository repo;
  late TimetableActions actions;

  setUp(() {
    repo = FakeScheduleRepository();
    actions = TimetableActions(
      repo,
      () => 'id',
      transaction: (action) => action(),
    );
  });

  test('undo removes a class change that was new', () async {
    await repo.saveException(cancelled);
    expect(await actions.undoException(cancelled), isTrue);
    expect(await repo.getExceptions(), isEmpty);
  });

  test('undo puts back the change it replaced', () async {
    await repo.saveException(cancelled);
    expect(
      await actions.undoException(cancelled, previous: roomChange),
      isTrue,
    );
    expect(await repo.getExceptions(), [roomChange]);
  });

  test('undo does nothing when the change was edited since', () async {
    await repo.saveException(roomChange);
    expect(await actions.undoException(cancelled), isFalse);
    expect(await repo.getExceptions(), [roomChange]);
  });
}
