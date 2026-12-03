import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// The two existing deletion scopes, presented as Stempel tickets.
class RepeatDeleteDialog extends StatelessWidget {
  const RepeatDeleteDialog({
    super.key,
    required this.taskTitle,
    this.isEvent = false,
  });

  final String taskTitle;
  final bool isEvent;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SelaRadii.pill),
        side: BorderSide(color: t.ink, width: 1.25),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: t.chrome,
                      child: Padding(
                        padding: const EdgeInsets.all(SelaSpacing.lg),
                        child: Row(
                          children: [
                            Icon(Icons.repeat, color: t.onChrome, size: 20),
                            const SizedBox(width: SelaSpacing.sm),
                            Expanded(
                              child: Text(
                                isEvent
                                    ? l10n.repeatDeleteEventTitle
                                    : l10n.repeatDeleteTitle,
                                style: SelaType.display(
                                  22,
                                  color: t.onChrome,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(SelaSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            taskTitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: t.inkMuted),
                          ),
                          const SizedBox(height: SelaSpacing.md),
                          _ScopeTicket(
                            key: const ValueKey('deleteOccurrence'),
                            title: l10n.repeatThis,
                            hint: l10n.repeatThisHint,
                            icon: Icons.event_busy_outlined,
                            onTap: () => Navigator.pop(context, true),
                          ),
                          const SizedBox(height: SelaSpacing.md),
                          _ScopeTicket(
                            key: const ValueKey('deleteFollowing'),
                            title: l10n.repeatFollowing,
                            hint: l10n.repeatFollowingHint,
                            icon: Icons.delete_outline,
                            destructive: true,
                            onTap: () => Navigator.pop(context, false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const DashedLine(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SelaSpacing.md,
                vertical: SelaSpacing.sm,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.actionCancel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeTicket extends StatelessWidget {
  const _ScopeTicket({
    super.key,
    required this.title,
    required this.hint,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });
  final String title, hint;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final color = destructive ? t.danger : t.inkMuted;
    return Ticket(
      fill: t.surface,
      stubColor: destructive
          ? Color.alphaBlend(t.danger.withValues(alpha: .08), t.surface)
          : t.surfaceAlt,
      stubWidth: 44,
      minHeight: 72,
      radius: SelaRadii.pill,
      side: BorderSide(color: destructive ? t.danger : t.line),
      tearColor: destructive ? t.danger : t.line,
      edgeNotches: true,
      stub: Icon(icon, size: 20, color: color),
      bodyPadding: const EdgeInsets.all(SelaSpacing.md),
      onTap: onTap,
      body: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SelaType.display(
                    19,
                    color: destructive ? t.danger : t.ink,
                    weight: FontWeight.w600,
                    height: 1.1,
                  ).copyWith(fontFeatures: const []),
                ),
                const SizedBox(height: SelaSpacing.xs),
                Text(
                  hint,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: t.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: SelaSpacing.xs),
          Icon(Icons.chevron_right, size: 16, color: t.inkMuted),
        ],
      ),
    );
  }
}
