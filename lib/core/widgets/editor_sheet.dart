import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// Opens [builder] in a scroll-controlled bottom sheet; returns what the
/// sheet pops with (null when dismissed).
Future<T?> showEditorSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: builder,
    );

/// Body of an editor bottom sheet: title, fields, Cancel / Save.
/// Keeps the fields above the keyboard.
class EditorSheet extends StatelessWidget {
  const EditorSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.error,
  });

  final String title;
  final List<Widget> children;

  /// Null disables Save.
  final VoidCallback? onSave;

  /// Validation message shown above the buttons.
  final String? error;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.actionCancel),
                ),
                const SizedBox(width: SelaSpacing.sm),
                FilledButton(
                  key: const ValueKey('editorSave'),
                  onPressed: onSave,
                  child: Text(l10n.actionSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
