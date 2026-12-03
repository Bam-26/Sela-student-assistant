import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/features/settings/screens/terms_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('About opens Terms & privacy', (tester) async {
    await pumpSelaApp(tester);
    await openTodayMenu(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Settings'));
    await tester.pump();
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final entry = find.byKey(const ValueKey('aboutTerms'));
    await tester.scrollUntilVisible(
      entry,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(entry);
    await tester.pump();
    await tester.tap(entry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TermsScreen), findsOneWidget);
    expect(find.text('Your plans stay on this phone'), findsOneWidget);
  });

  for (final locale in [const Locale('en'), const Locale('id')]) {
    testWidgets(
      'storage, text AI, microphone and quota details (${locale.languageCode})',
      (tester) async {
        await tester.pumpWidget(
          localizedTestApp(const TermsScreen(), locale: locale),
        );
        final l10n = AppLocalizations.of(
          tester.element(find.byType(TermsScreen)),
        );
        expect(find.text(l10n.termsTitle), findsOneWidget);
        for (final text in [
          l10n.termsLocalTitle,
          l10n.termsTextTitle,
          l10n.termsVoiceTitle,
          l10n.termsUsageTitle,
        ]) {
          await tester.scrollUntilVisible(
            find.text(text),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(text), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
