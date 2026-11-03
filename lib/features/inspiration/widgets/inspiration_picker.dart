import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/app_settings.dart';

/// Quote / Bible verse / Mix / None, with a line on how it behaves. Used by
/// onboarding and Settings.
class InspirationPicker extends StatelessWidget {
  const InspirationPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final InspirationMode value;
  final ValueChanged<InspirationMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: SelaSpacing.sm,
          runSpacing: SelaSpacing.xs,
          children: [
            for (final mode in InspirationMode.values)
              ChoiceChip(
                key: ValueKey('inspiration-${mode.name}'),
                label: Text(switch (mode) {
                  InspirationMode.quote => l10n.inspirationQuote,
                  InspirationMode.verse => l10n.inspirationVerse,
                  InspirationMode.mix => l10n.inspirationMix,
                  InspirationMode.none => l10n.inspirationNone,
                }),
                selected: value == mode,
                onSelected: (_) => onChanged(mode),
              ),
          ],
        ),
        const SizedBox(height: SelaSpacing.xs),
        Text(
          l10n.inspirationHelp,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: t.inkMuted),
        ),
      ],
    );
  }
}
