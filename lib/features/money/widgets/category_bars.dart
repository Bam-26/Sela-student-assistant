import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/entities/expense.dart';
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
    this.onTap,
  });

  final List<CategoryTotal> categories;
  final String currency;

  /// Tapping a bar opens that category's expenses.
  final ValueChanged<ExpenseCategory>? onTap;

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
    final total = categories.fold(0, (sum, c) => sum + c.amountMinor);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: [
        for (final c in categories)
          InkWell(
            key: ValueKey('categoryBar-${c.category.name}'),
            onTap: onTap == null ? null : () => onTap!(c.category),
            child: Padding(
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
                      Text.rich(
                        TextSpan(
                          text: Fmt.money(context, c.amountMinor, currency),
                          children: [
                            // Share of the month's spending, not of the bar.
                            TextSpan(
                              text: ' · ${_percent(c.amountMinor, total)}%',
                              style: TextStyle(color: t.inkMuted),
                            ),
                          ],
                        ),
                        style: SelaType.mono(13, color: t.ink),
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
                      size: const Size.fromHeight(8),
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
          ),
      ],
    );
  }
}

int _percent(int part, int total) =>
    total <= 0 ? 0 : (part * 100 / total).round();

/// A flat track with a square-ended fill [fraction] (0..1) of its width.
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
    const radius = Radius.circular(2);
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
