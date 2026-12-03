import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/today_button.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/services/ai_service.dart';
import '../../inspiration/widgets/inspiration_picker.dart';
import '../../schedule/providers.dart';
import '../widgets/about_settings.dart';
import '../widgets/data_settings.dart';
import '../widgets/notification_settings.dart';
import '../widgets/settings_ticket_section.dart';

/// More → Settings (SPEC F14): name, study days, active hours, semester and
/// courses, notifications, currency, AI, theme, language, backup / reset and
/// about. Changes save immediately.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;
    final semester = ref.watch(activeSemesterProvider).value;
    final courses = ref.watch(coursesProvider).value ?? const [];
    final notifier = ref.read(settingsProvider.notifier);
    if (settings == null) {
      return Scaffold(
        appBar: AppBar(
          leadingWidth: 52,
          titleSpacing: 0,
          title: Text(l10n.moreSettings),
          actions: const [TodayButton()],
        ),
        body: settingsAsync.hasError
            ? ErrorState(onRetry: () => ref.invalidate(settingsProvider))
            : const LoadingState(),
      );
    }
    void edit(AppSettings Function(AppSettings s) change) =>
        notifier.edit(change);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 52,
        titleSpacing: 0,
        title: Text(l10n.moreSettings),
        actions: const [TodayButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.xl,
          0,
          SelaSpacing.xl,
          SelaSpacing.xxl,
        ),
        children: [
          SettingsTicketSection(
            title: l10n.settingsSectionYou,
            icon: Icons.person_outline,
            contentPadding: const EdgeInsets.fromLTRB(13, 0, 13, 13),
            children: [
              ListTile(
                key: const ValueKey('settingsName'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.settingsName),
                subtitle: Text(
                  settings.name.isEmpty ? l10n.settingsNotSet : settings.name,
                ),
                onTap: () async {
                  final name = await showDialog<String>(
                    context: context,
                    builder: (_) => _NameDialog(initial: settings.name),
                  );
                  if (name != null) edit((s) => s.copyWith(name: name.trim()));
                },
              ),
              Text(l10n.settingsTheme),
              const SizedBox(height: SelaSpacing.sm),
              SegmentedButton<AppThemeMode>(
                // Like every other switch: the ✓ squeezed "System" onto
                // two lines.
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) =>
                    edit((s) => s.copyWith(themeMode: v.first)),
              ),
              InspirationPicker(
                value: settings.inspiration,
                onChanged: (m) => edit((s) => s.copyWith(inspiration: m)),
              ),
            ],
          ),
          SettingsTicketSection(
            title: l10n.settingsSectionSchedule,
            icon: Icons.wb_sunny_outlined,
            children: [
              Text(l10n.settingsStudyDays),
              const SizedBox(height: SelaSpacing.sm),
              StudyDaysPicker(
                selected: settings.studyDays,
                onChanged: (days) => edit((s) => s.copyWith(studyDays: days)),
              ),
              const SizedBox(height: SelaSpacing.md),
              Text(l10n.settingsActiveHours),
              TimeOfDayTile(
                label: l10n.labelFrom,
                minutes: settings.activeStartMinutes,
                onChanged: (m) =>
                    edit((s) => s.copyWith(activeStartMinutes: m)),
              ),
              TimeOfDayTile(
                label: l10n.labelTo,
                minutes: settings.activeEndMinutes,
                onChanged: (m) => edit((s) => s.copyWith(activeEndMinutes: m)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.view_week_outlined),
                title: Text(l10n.settingsSemester),
                subtitle: Text(semester?.name ?? l10n.semesterNone),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.timetable),
              ),
              ListTile(
                key: const ValueKey('settingsCourses'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.school_outlined),
                title: Text(l10n.settingsCourses),
                subtitle: Text(
                  courses.isEmpty
                      ? l10n.settingsNotSet
                      : courses.map((c) => c.code).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.timetable),
              ),
            ],
          ),
          SettingsTicketSection(
            title: l10n.settingsSectionNotifications,
            icon: Icons.notifications_none,
            children: [
              SwitchListTile(
                key: const ValueKey('settingsGotIt'),
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.free_breakfast_outlined),
                title: Text(l10n.settingsGotIt),
                subtitle: Text(l10n.settingsGotItHint),
                value: settings.mealRestSuggestionsEnabled,
                onChanged: (on) =>
                    edit((s) => s.copyWith(mealRestSuggestionsEnabled: on)),
              ),
              NotificationSettings(settings: settings),
            ],
          ),
          SettingsTicketSection(
            title: l10n.settingsSectionData,
            icon: Icons.tune,
            children: [
              ListTile(
                key: const ValueKey('settingsAiVoice'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.key_outlined),
                title: Text(l10n.settingsAiVoice),
                subtitle: Text(l10n.settingsAiVoiceSub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.aiVoice),
              ),
              SwitchListTile(
                key: const ValueKey('settingsAi'),
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.auto_awesome_outlined),
                title: Text(l10n.settingsAiToggle),
                subtitle: Text(switch (ref.watch(aiStatusProvider)) {
                  AiStatus.notConfigured => l10n.aiStatusNotConfigured,
                  AiStatus.ready => l10n.aiStatusReady,
                  AiStatus.disabledByUser => l10n.aiStatusOff,
                }, key: const ValueKey('aiStatus')),
                value: settings.aiEnabled,
                onChanged: (on) => edit((s) => s.copyWith(aiEnabled: on)),
              ),
              Text(
                l10n.settingsAiHint,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: t.inkMuted),
              ),
              const SizedBox(height: SelaSpacing.md),
              Text(l10n.settingsCurrency),
              const SizedBox(height: SelaSpacing.sm),
              CurrencyPicker(
                value: settings.currency,
                onChanged: (c) => edit((s) => s.copyWith(currency: c)),
              ),
              const DataSettings(),
              const AboutSettings(),
            ],
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsName),
      content: TextField(
        key: const ValueKey('nameField'),
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: l10n.onbNameHint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('nameSave'),
          onPressed: () => Navigator.pop(context, _name.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
