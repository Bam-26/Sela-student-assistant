import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import 'onboarding_step.dart';

/// Step "your classes": import XMUM, add manually, or skip (via Next).
class TimetableStep extends StatelessWidget {
  const TimetableStep({
    super.key,
    required this.mood,
    required this.importing,
    required this.importedCount,
    required this.manual,
    required this.onImport,
    required this.onManual,
  });

  final SelaMood mood;
  final bool importing;

  /// Classes imported so far (null = no import yet).
  final int? importedCount;
  final bool manual;
  final VoidCallback onImport;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final status = importedCount != null
        ? l10n.importDone(importedCount!)
        : manual
        ? l10n.addManuallyNote
        : null;
    return OnboardingStep(
      title: l10n.onbTimetableTitle,
      body: l10n.onbTimetableBody,
      mood: mood,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonalIcon(
            key: const ValueKey('importXmum'),
            onPressed: importing ? null : onImport,
            icon: importing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_outlined),
            label: Text(l10n.importXmum),
          ),
          const SizedBox(height: SelaSpacing.md),
          OutlinedButton.icon(
            onPressed: importing ? null : onManual,
            icon: const Icon(Icons.edit_calendar_outlined),
            label: Text(l10n.addManually),
          ),
          if (status != null) ...[
            const SizedBox(height: SelaSpacing.lg),
            Text(status, style: TextStyle(color: t.success)),
          ],
        ],
      ),
    );
  }
}
