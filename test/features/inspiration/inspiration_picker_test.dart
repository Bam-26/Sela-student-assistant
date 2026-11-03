import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/features/inspiration/widgets/inspiration_picker.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows every choice and reports the tapped one', (tester) async {
    InspirationMode? picked;
    await tester.pumpWidget(
      localizedTestApp(
        InspirationPicker(
          value: InspirationMode.quote,
          onChanged: (mode) => picked = mode,
        ),
      ),
    );
    await tester.pump();

    for (final mode in InspirationMode.values) {
      expect(find.byKey(ValueKey('inspiration-${mode.name}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('inspiration-verse')));
    expect(picked, InspirationMode.verse);
  });

  test('the choice is saved, and defaults to quote', () {
    const settings = AppSettings(inspiration: InspirationMode.mix);
    expect(
      AppSettings.fromJson(settings.toJson()).inspiration,
      InspirationMode.mix,
    );
    expect(
      AppSettings.fromJson(const <String, Object?>{}).inspiration,
      InspirationMode.quote,
    );
  });
}
