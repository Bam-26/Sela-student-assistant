import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// Describes the app's actual local storage and optional AI/voice flows.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const TermsScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.termsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(SelaSpacing.xl),
        children: [
          for (final (title, body) in [
            (l10n.termsLocalTitle, l10n.termsLocalBody),
            (l10n.termsTextTitle, l10n.termsTextBody),
            (l10n.termsVoiceTitle, l10n.termsVoiceBody),
            (l10n.termsUsageTitle, l10n.termsUsageBody),
          ]) ...[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: SelaSpacing.sm),
            Text(body, style: TextStyle(color: t.inkMuted)),
            const SizedBox(height: SelaSpacing.xl),
          ],
        ],
      ),
    );
  }
}
