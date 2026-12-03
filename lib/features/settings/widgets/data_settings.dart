import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/services/backup_service.dart';

/// Settings → Your data: export / import a JSON backup, reset everything.
class DataSettings extends ConsumerWidget {
  const DataSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Column(
      children: [
        ListTile(
          key: const ValueKey('backupExport'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.ios_share_outlined),
          title: Text(l10n.backupExport),
          subtitle: Text(l10n.backupExportHint),
          onTap: () => _export(context, ref),
        ),
        ListTile(
          key: const ValueKey('backupImport'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.file_open_outlined),
          title: Text(l10n.backupImport),
          subtitle: Text(l10n.backupImportHint),
          onTap: () => importBackupFlow(context, ref),
        ),
        ListTile(
          key: const ValueKey('resetData'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.delete_forever_outlined, color: t.danger),
          title: Text(l10n.resetData, style: TextStyle(color: t.danger)),
          subtitle: Text(l10n.resetHint),
          onTap: () => _reset(context, ref),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await ref.read(backupServiceProvider).exportJson();
      final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
      await ref
          .read(backupFileServiceProvider)
          .share(json, 'sela-backup-${today.toIso()}.json');
      Haptics.success();
      _say(messenger, l10n.backupExported);
    } on Object {
      _say(messenger, l10n.backupFailed);
    }
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final first = await _confirm(
      context,
      key: 'resetConfirm1',
      title: l10n.resetConfirm1Title,
      body: l10n.resetConfirm1Body,
      action: l10n.resetAction,
    );
    if (!first || !context.mounted) return;
    final second = await _confirm(
      context,
      key: 'resetConfirm2',
      title: l10n.resetConfirm2Title,
      body: l10n.resetConfirm2Body,
      action: l10n.resetConfirmAction,
    );
    if (!second) return;
    final services = ref.read(backupServiceProvider);
    try {
      await services.resetAll();
    } on Object {
      if (context.mounted) {
        _showMessage(ScaffoldMessenger.of(context), l10n.backupFailed);
      }
      return;
    }
    Haptics.delete();
    // onboardingDone is false again → the router sends the user to
    // onboarding.
    ref.invalidate(settingsProvider);
  }

  static void _say(ScaffoldMessengerState messenger, String text) =>
      _showMessage(messenger, text);
}

void _showMessage(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(selaSnackBar(content: Text(text)));

/// Pick a backup file → confirm → replace all data. Returns true when the
/// backup was restored; the user is told about every failure. Shared by
/// Settings and onboarding.
Future<bool> importBackupFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final String? json;
  try {
    json = await ref.read(backupFileServiceProvider).pickJson();
  } on Object {
    _showMessage(messenger, l10n.backupFailed);
    return false;
  }
  if (json == null || !context.mounted) return false;
  final ok = await _confirm(
    context,
    key: 'importConfirm',
    title: l10n.backupImportConfirmTitle,
    body: l10n.backupImportConfirmBody,
    action: l10n.backupImportAction,
  );
  if (!ok) return false;
  try {
    await ref.read(backupServiceProvider).importJson(json);
  } on BackupFormatException {
    _showMessage(messenger, l10n.backupInvalid);
    return false;
  } on Object {
    _showMessage(messenger, l10n.backupFailed);
    return false;
  }
  Haptics.success();
  // Settings are loaded once; everything else is a live stream.
  ref.invalidate(settingsProvider);
  _showMessage(messenger, l10n.backupImported);
  return true;
}

Future<bool> _confirm(
  BuildContext context, {
  required String key,
  required String title,
  required String body,
  required String action,
}) async {
  final l10n = AppLocalizations.of(context);
  final t = SelaTokens.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: ValueKey(key),
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: ValueKey('$key-ok'),
          style: FilledButton.styleFrom(backgroundColor: t.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}
