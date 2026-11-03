import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/app_settings.dart';
import '../../inspiration/widgets/inspiration_picker.dart';
import 'onboarding_step.dart';

/// Screen 4: briefing times, the daily inspiration, currency, and why
/// notifications are asked for.
class LastTouchesStep extends StatelessWidget {
  const LastTouchesStep({
    super.key,
    required this.mood,
    required this.settings,
    required this.onChanged,
  });

  final SelaMood mood;
  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final help = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: t.inkMuted);
    return OnboardingStep(
      title: l10n.onbLastTitle,
      mood: mood,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingQuestion(
            label: l10n.onbBriefingLabel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldPair(
                  first: TimeField(
                    key: const ValueKey('briefingMorning'),
                    label: l10n.briefingMorning,
                    minutes: settings.morningBriefingMinutes,
                    onChanged: (m) =>
                        onChanged(settings.copyWith(morningBriefingMinutes: m)),
                  ),
                  second: TimeField(
                    key: const ValueKey('briefingTomorrow'),
                    label: l10n.briefingTomorrow,
                    minutes: settings.tomorrowSummaryMinutes,
                    onChanged: (m) =>
                        onChanged(settings.copyWith(tomorrowSummaryMinutes: m)),
                  ),
                ),
                const SizedBox(height: SelaSpacing.sm),
                Text(l10n.onbMorningHelp, style: help),
                const SizedBox(height: SelaSpacing.xs),
                Text(l10n.onbTomorrowHelp, style: help),
              ],
            ),
          ),
          OnboardingQuestion(
            label: l10n.onbInspirationLabel,
            child: InspirationPicker(
              value: settings.inspiration,
              onChanged: (m) => onChanged(settings.copyWith(inspiration: m)),
            ),
          ),
          OnboardingQuestion(
            label: l10n.onbCurrencyLabel,
            child: CurrencyPicker(
              value: settings.currency,
              onChanged: (c) => onChanged(settings.copyWith(currency: c)),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.notifications_none_outlined, color: t.inkMuted),
              const SizedBox(width: SelaSpacing.md),
              Expanded(
                child: Text(
                  l10n.onbNotifWhy,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.inkMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
