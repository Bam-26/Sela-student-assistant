import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'stempel.dart';

/// Opens [builder] in a scroll-controlled bottom sheet; returns what the
/// sheet pops with (null when dismissed).
///
/// The sheet opens inside the shell, so the shell's snackbar (e.g. the
/// last save's Undo) would sit on top of the sheet's Save button. Close it
/// first: starting a new edit ends the previous Undo.
Future<T?> showEditorSheet<T>(BuildContext context, WidgetBuilder builder) {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: builder,
  );
}

/// Body of an editor bottom sheet: title, fields, Cancel / Save.
/// Keeps the fields above the keyboard.
class EditorSheet extends StatelessWidget {
  const EditorSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.error,
    this.saveLabel,
    this.leadingAction,
  });

  final String title;
  final List<Widget> children;

  /// Null disables Save.
  final VoidCallback? onSave;

  /// Validation message shown above the buttons.
  final String? error;
  final String? saveLabel;
  final Widget? leadingAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.xl,
          0,
          SelaSpacing.xl,
          SelaSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: SelaSpacing.lg),
            ...children,
            if (error != null) ...[
              const SizedBox(height: SelaSpacing.sm),
              Text(error!, style: TextStyle(color: t.danger)),
            ],
            const SizedBox(height: SelaSpacing.lg),
            if (leadingAction != null) ...[
              const DashedLine(),
              const SizedBox(height: SelaSpacing.md),
            ],
            Wrap(
              alignment: leadingAction == null
                  ? WrapAlignment.end
                  : WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: SelaSpacing.sm,
              runSpacing: SelaSpacing.sm,
              children: [
                ?leadingAction,
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SelaSpacing.sm,
                  runSpacing: SelaSpacing.sm,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.actionCancel),
                    ),
                    FilledButton(
                      key: const ValueKey('editorSave'),
                      onPressed: onSave,
                      child: Text(saveLabel ?? l10n.actionSave),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A small red ink stamp for the editor's destructive action.
class DeleteStampButton extends StatelessWidget {
  const DeleteStampButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Transform.rotate(
      angle: -0.035,
      child: OutlinedButton.icon(
        key: const ValueKey('itemDelete'),
        onPressed: onPressed,
        icon: const Icon(Icons.delete_outline, size: 18),
        label: Text(AppLocalizations.of(context).actionDelete),
        style: OutlinedButton.styleFrom(
          foregroundColor: t.danger,
          side: BorderSide(
            color: onPressed == null ? t.line : t.danger,
            width: 1.5,
          ),
          minimumSize: const Size(96, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SelaRadii.pill),
          ),
        ),
      ),
    );
  }
}
