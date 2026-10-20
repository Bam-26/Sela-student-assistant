import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/money_summary.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;
import '../category_style.dart';

/// This month's spending per category: one custom-painted horizontal bar
/// per category, scaled to the largest. Bars grow in unless reduced motion
/// is on.
class CategoryBars extends StatelessWidget {
  const CategoryBars({
    super.key,
    required this.categories,
    required this.currency,
  });

  final List<CategoryTotal> categories;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    if (categories.isEmpty) {
      return Text(
        l10n.moneyNoCategory,
        style: text.bodyMedium?.copyWith(color: t.inkMuted),
      );
    }
    final max = categories.first.amountMinor;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: [
        for (final c in categories)
          Padding(
            key: ValueKey('categoryBar-${c.category.name}'),
            padding: const EdgeInsets.only(bottom: SelaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      CategoryStyle.icon(c.category),
                      size: 18,
                      color: CategoryStyle.color(c.category),
                    ),
                    const SizedBox(width: SelaSpacing.sm),
                    Expanded(
                      child: Text(
                        categoryLabel(l10n, c.category),
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge,
                      ),
                    ),
                    const SizedBox(width: SelaSpacing.sm),
                    Text(
                      Fmt.money(context, c.amountMinor, currency),
                      style: text.labelLarge?.copyWith(color: t.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: SelaSpacing.xs),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, grow, _) => CustomPaint(
                    size: const Size.fromHeight(10),
                    painter: CategoryBarPainter(
                      fraction: max == 0 ? 0 : c.amountMinor / max * grow,
                      color: CategoryStyle.color(c.category),
                      track: t.surfaceAlt,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A rounded track with a rounded fill [fraction] (0..1) of its width.
class CategoryBarPainter extends CustomPainter {
  const CategoryBarPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  final double fraction;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, radius),
      Paint()..color = track,
    );
    final f = fraction.clamp(0.0, 1.0);
    if (f <= 0) return;
    // Never thinner than a dot, so small categories stay visible.
    final width = (size.width * f).clamp(size.height, size.width);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, width, size.height), radius),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(CategoryBarPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}
