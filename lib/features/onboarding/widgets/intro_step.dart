import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import 'onboarding_step.dart';

/// Screen 1: who Sela is and the four things she does.
class IntroStep extends StatelessWidget {
  const IntroStep({super.key, required this.mood});

  final SelaMood mood;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return OnboardingStep(
      title: l10n.onbWelcomeTitle,
      body: l10n.onbWelcomeBody,
      mood: mood,
      bigMascot: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FeatureRow(
            icon: Icons.today_outlined,
            color: CoursePalette.colors[4], // sky
            title: l10n.onbFeatureTodayTitle,
            body: l10n.onbFeatureTodayBody,
          ),
          _FeatureRow(
            icon: Icons.event_repeat_outlined,
            color: CoursePalette.colors[0], // coral
            title: l10n.onbFeatureChangesTitle,
            body: l10n.onbFeatureChangesBody,
          ),
          _FeatureRow(
            icon: Icons.edit_note_outlined,
            color: CoursePalette.colors[5], // grape
            title: l10n.onbFeatureTypeTitle,
            body: l10n.onbFeatureTypeBody,
          ),
          _FeatureRow(
            icon: Icons.auto_awesome_outlined,
            color: CoursePalette.colors[3], // mint
            title: l10n.onbFeatureFreeTitle,
            body: l10n.onbFeatureFreeBody,
          ),
          const SizedBox(height: SelaSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline, size: 16, color: t.inkMuted),
              const SizedBox(width: SelaSpacing.sm),
              Expanded(
                child: Text(
                  l10n.onbReassure,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.lg),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ink icon on a tint with a full-color ring: the palette color
            // stays visible and the icon keeps its contrast on all 8 colors.
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CoursePalette.tint(color, background: t.surface),
                border: Border.all(color: color, width: 1.5),
              ),
              child: Icon(icon, size: 20, color: t.ink),
            ),
            const SizedBox(width: SelaSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: text.labelMedium?.copyWith(
                      color: t.inkMuted,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
