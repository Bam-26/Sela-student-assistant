import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/app_settings.dart';
import 'onboarding_step.dart';

/// Screen 2: name, study days, active hours.
class AboutYouStep extends StatelessWidget {
  const AboutYouStep({
    super.key,
    required this.mood,
    required this.name,
    required this.settings,
    required this.onChanged,
  });

  final SelaMood mood;
  final TextEditingController name;
  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingStep(
      title: l10n.onbAboutTitle,
      mood: mood,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: TextField(
              key: const ValueKey('onboardingName'),
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.onbNameLabel,
                hintText: l10n.onbNameTitle,
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
          ),
          OnboardingQuestion(
            label: l10n.onbStudyDaysLabel,
            helper: l10n.onbStudyDaysHelper,
            child: StudyDaysPicker(
              selected: settings.studyDays,
              onChanged: (days) =>
                  onChanged(settings.copyWith(studyDays: days)),
            ),
          ),
          OnboardingQuestion(
            label: l10n.onbHoursLabel,
            helper: l10n.onbHoursHelper,
            child: FieldPair(
              first: TimeField(
                key: const ValueKey('activeFrom'),
                label: l10n.labelFrom,
                minutes: settings.activeStartMinutes,
                onChanged: (m) =>
                    onChanged(settings.copyWith(activeStartMinutes: m)),
              ),
              second: TimeField(
                key: const ValueKey('activeTo'),
                label: l10n.labelTo,
                minutes: settings.activeEndMinutes,
                onChanged: (m) =>
                    onChanged(settings.copyWith(activeEndMinutes: m)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
