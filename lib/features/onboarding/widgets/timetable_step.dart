import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// Timetable choice on screen 3: import XMUM, add classes later, or skip.
/// After an import only its result (with "Change") is shown: the classes are
/// already saved, so "skip" would no longer be true.
class TimetableOptions extends StatelessWidget {
  const TimetableOptions({
    super.key,
    required this.importing,
    required this.importSummary,
    required this.manual,
    required this.onImport,
    required this.onManualChanged,
  });

  final bool importing;

  /// "5 courses, 8 classes" after an import, otherwise null.
  final String? importSummary;

  /// True when "Add classes later" is the current choice.
  final bool manual;
  final VoidCallback onImport;
  final ValueChanged<bool> onManualChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final summary = importSummary;
    if (summary != null) {
      return _Card(
        selected: true,
        leading: Icon(Icons.check_circle_outline, color: t.success),
        title: summary,
        trailing: TextButton(
          key: const ValueKey('onbChangeImport'),
          onPressed: importing ? null : onImport,
          child: Text(l10n.onbChange),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          key: const ValueKey('importXmum'),
          leading: importing
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(Icons.upload_file_outlined, color: t.brand),
          title: l10n.importXmum,
          onTap: importing ? null : onImport,
        ),
        const SizedBox(height: SelaSpacing.sm),
        _Card(
          key: const ValueKey('onbAddLater'),
          selected: manual,
          leading: Icon(Icons.event_available_outlined, color: t.inkMuted),
          title: l10n.onbAddLater,
          subtitle: l10n.onbAddLaterHint,
          onTap: importing ? null : () => onManualChanged(true),
        ),
        const SizedBox(height: SelaSpacing.sm),
        _Card(
          key: const ValueKey('onbSkipTimetable'),
          selected: !manual,
          leading: Icon(Icons.schedule_outlined, color: t.inkMuted),
          title: l10n.onbSkipNow,
          onTap: importing ? null : () => onManualChanged(false),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: selected ? t.brandSoft : t.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.block),
          side: BorderSide(
            color: selected ? t.brand : t.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SelaSpacing.md,
                vertical: SelaSpacing.sm,
              ),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: SelaSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        if (subtitle != null)
                          Text(subtitle!, style: text.bodySmall),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (selected)
                    Icon(Icons.check, size: 20, color: t.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
