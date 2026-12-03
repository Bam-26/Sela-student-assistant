import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/entities/app_settings.dart';
import '../../briefing/providers.dart';

/// Class reminder choices in minutes (0 = off).
const classReminderChoices = [0, 5, 10, 15, 30, 60];

/// Settings → Notifications: master switch and native permission, briefing times,
/// class reminder lead time. Changes save immediately (and re-plan).
class NotificationSettings extends ConsumerStatefulWidget {
  const NotificationSettings({super.key, required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<NotificationSettings> createState() =>
      _NotificationSettingsState();
}

class _NotificationSettingsState extends ConsumerState<NotificationSettings> {
  bool _busy = false;

  Future<void> _setEnabled(bool enabled) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      var allowed = false;
      if (enabled) {
        final scheduler = ref.read(notificationSchedulerProvider);
        allowed =
            await scheduler.isPermissionGranted() ||
            await scheduler.requestPermission();
      }
      if (!mounted) return;
      ref.invalidate(notificationPermissionProvider);
      await ref
          .read(settingsProvider.notifier)
          .edit((s) => s.copyWith(notificationsEnabled: allowed));
      await ref.read(reminderSyncProvider.notifier).replanNow();
      if (enabled && !allowed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          selaSnackBar(
            content: Text(AppLocalizations.of(context).notifPermissionDenied),
          ),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          selaSnackBar(
            content: Text(AppLocalizations.of(context).itemSaveFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;

    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final granted = ref.watch(notificationPermissionProvider).value;
    void edit(AppSettings Function(AppSettings s) change) =>
        ref.read(settingsProvider.notifier).edit(change);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('notifPermission'),
          contentPadding: EdgeInsets.zero,
          secondary: Icon(
            settings.notificationsEnabled && granted == true
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            color: settings.notificationsEnabled && granted == true
                ? t.success
                : t.inkMuted,
          ),
          title: Text(
            settings.notificationsEnabled && granted == true
                ? l10n.notifPermissionOn
                : l10n.notifPermissionOff,
          ),
          subtitle: granted == false ? Text(l10n.notifPermissionHint) : null,
          value: settings.notificationsEnabled && granted == true,
          onChanged: _busy || granted == null ? null : _setEnabled,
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
