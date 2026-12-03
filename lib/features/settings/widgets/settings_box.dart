import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// A paper box with a small caps header and rows under it (AI & Voice).
class SettingsBox extends StatelessWidget {
  const SettingsBox({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Material(
      color: t.surface,
      borderRadius: BorderRadius.circular(SelaRadii.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: t.surfaceAlt,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SelaSpacing.md,
                vertical: SelaSpacing.sm,
              ),
              child: Text(
                title,
                style: SelaType.display(13, color: t.inkMuted, tracking: 1.4),
              ),
            ),
          ),
          for (final child in children) ...[
            Divider(height: 1.5, thickness: 1.5, color: t.line),
            child,
          ],
        ],
      ),
    );
  }
}

/// How a row's icon square looks.
enum RowTone { on, off, problem }

/// One row: icon square, small caps label, title, detail lines, an optional
/// stamp, and an action on the right ("Add ›", "Change ›").
class SettingsBoxRow extends StatelessWidget {
  const SettingsBoxRow({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.detail,
    this.stamp,
    this.stampColor,
    this.extra,
    this.action,
    this.onTap,
    this.tone = RowTone.on,
  });

  final IconData icon;
  final String label;
  final String title;
  final String? detail;
  final String? stamp;
  final Color? stampColor;

  /// Anything else under the detail (a meter, a link).
  final Widget? extra;
  final String? action;
  final VoidCallback? onTap;
  final RowTone tone;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final (square, glyph) = switch (tone) {
      RowTone.on => (t.chrome, t.onChrome),
      RowTone.off => (t.line, t.inkMuted),
      RowTone.problem => (t.danger, Colors.white),
    };
    final row = Padding(
      padding: const EdgeInsets.all(SelaSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: square,
              borderRadius: BorderRadius.circular(SelaRadii.block),
            ),
            child: Icon(icon, size: 18, color: glyph),
          ),
          const SizedBox(width: SelaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: SelaType.display(12, color: t.inkMuted, tracking: 1.2),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: t.ink,
                  ),
                ),
                if (detail case final d?)
                  Text(d, style: TextStyle(fontSize: 12.5, color: t.inkMuted)),
                ?extra,
                if (stamp case final s?)
                  Padding(
                    padding: const EdgeInsets.only(top: SelaSpacing.xs),
                    child: StampLabel(
                      label: s,
                      color: stampColor ?? t.success,
                      angle: 0,
                    ),
                  ),
              ],
            ),
          ),
          if (action case final a?) ...[
            const SizedBox(width: SelaSpacing.sm),
            Text(
              '$a ›',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: t.brand,
              ),
            ),
          ],
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}
