import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/core/widgets/stempel.dart';
import 'package:sela/features/input/widgets/chip_editors.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

final _courses = [
  Sample.course(),
  Sample.course(id: 'course-swe401', code: 'SWE401'),
];

/// Opens the picker; [onResult] gets what it pops.
Future<void> _open(
  WidgetTester tester, {
  String? currentId,
  ValueChanged<String?>? onResult,
}) async {
  await tester.pumpWidget(
    localizedTestApp(
      Builder(
        builder: (context) => TextButton(
          // Await first: `onResult?.call(await …)` would skip the picker
          // entirely when onResult is null.
          onPressed: () async {
            final picked = await pickCourse(context, _courses, currentId);
            onResult?.call(picked);
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows each course as a ticket; the picked one has a navy '
      'stub and no stamp', (tester) async {
    await _open(tester, currentId: 'course-swe403');

    expect(find.text('Pick course'), findsOneWidget);
    expect(find.text('Which class is it for?'), findsOneWidget);
    expect(find.text('SWE403'), findsOneWidget);
    expect(find.text('SWE401'), findsOneWidget);
    expect(find.text('Data Mining'), findsNWidgets(2));
    expect(find.text('No course'), findsOneWidget);
    expect(find.byType(StampLabel), findsNothing);
    final t = SelaTokens.of(tester.element(find.text('Pick course')));
    Ticket ticket(String id) =>
        tester.widget<Ticket>(find.byKey(ValueKey('pickCourse-$id')));
    expect(ticket('course-swe403').stubColor, t.chrome);
    expect(ticket('course-swe401').stubColor, t.surfaceAlt);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a course returns its id; No course returns empty', (
    tester,
  ) async {
    String? result;
    await _open(tester, onResult: (r) => result = r);
    await tester.tap(find.byKey(const ValueKey('pickCourse-course-swe401')));
    await tester.pumpAndSettle();
    expect(result, 'course-swe401');

    await _open(tester, onResult: (r) => result = r);
    await tester.tap(find.byKey(const ValueKey('pickCourse-none')));
    await tester.pumpAndSettle();
    expect(result, '');
  });
}
