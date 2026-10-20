import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../briefing/providers.dart';

/// Class reminder choices in minutes (0 = off).
const classReminderChoices = [0, 5, 10, 15, 30, 60];

/// Settings → Notifications: permission status + button, briefing times,
/// class reminder lead time. Changes save immediately (and re-plan).
class NotificationSettings extends ConsumerWidget {
  const NotificationSettings({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final granted = ref.watch(notificationPermissionProvider).value;
    void edit(AppSettings Function(AppSettings s) change) =>
        ref.read(settingsProvider.notifier).edit(change);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          key: const ValueKey('notifPermission'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            granted == true
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            color: granted == true ? t.success : t.inkMuted,
          ),
          title: Text(
            granted == true ? l10n.notifPermissionOn : l10n.notifPermissionOff,
          ),
          subtitle: granted == false ? Text(l10n.notifPermissionHint) : null,
          trailing: granted == false
              ? FilledButton.tonal(
                  key: const ValueKey('notifAllow'),
                  onPressed: () async {
                    await ref
                        .read(notificationSchedulerProvider)
                        .requestPermission();
                    ref.invalidate(notificationPermissionProvider);
                  },
                  child: Text(l10n.notifPermissionAllow),
                )
              : null,
        ),
        TimeOfDayTile(
          key: const ValueKey('settingsMorning'),
          label: l10n.briefingMorning,
          icon: Icons.wb_sunny_outlined,
          minutes: settings.morningBriefingMinutes,
          onChanged: (m) => edit((s) => s.copyWith(morningBriefingMinutes: m)),
        ),
        TimeOfDayTile(
          key: const ValueKey('settingsTomorrow'),
          label: l10n.briefingTomorrow,
          icon: Icons.nights_stay_outlined,
          minutes: settings.tomorrowSummaryMinutes,
          onChanged: (m) => edit((s) => s.copyWith(tomorrowSummaryMinutes: m)),
        ),
        const SizedBox(height: SelaSpacing.sm),
        Text(l10n.settingsClassReminder),
        const SizedBox(height: SelaSpacing.sm),
        Wrap(
          spacing: SelaSpacing.sm,
          runSpacing: SelaSpacing.sm,
          children: [
            for (final m in {
              ...classReminderChoices,
              settings.classReminderMinutes,
            }.toList()..sort())
              ChoiceChip(
                key: ValueKey('reminder-$m'),
                label: Text(
                  m == 0 ? l10n.reminderOff : l10n.reminderMinutesBefore(m),
                ),
                selected: settings.classReminderMinutes == m,
                onSelected: (_) =>
                    edit((s) => s.copyWith(classReminderMinutes: m)),
              ),
          ],
        ),
      ],
    );
  }
}
