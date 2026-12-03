import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/stacked_week_layout.dart';
import '../../../domain/entities/time_types.dart';
import 'week_page.dart' show weekGutter;

/// "Now" over the week grid: the time in red in the hour column (like the
/// "14:33" on Today), a faint red line across every day, and a bold one over
/// today's column, above its blocks. Only this widget follows the minute.
class WeekNowLine extends ConsumerWidget {
  const WeekNowLine({
    super.key,
    required this.scale,
    required this.startMinutes,
    required this.height,
    required this.todayIndex,
    required this.columns,
  });

  final StackedWeekLayout scale;
  final int startMinutes;

  /// Height of the grid; nothing is drawn below it.
  final double height;

  /// Today's column among [columns].
  final int todayIndex;
  final int columns;

  static const double _labelHeight = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider.select(MinutesOfDay.fromDateTime));
    if (now < startMinutes) return const SizedBox.shrink();
    final y = scale.y(now) - scale.y(startMinutes);
    if (y > height) return const SizedBox.shrink();
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final time = MinutesOfDay.format(now);
    return LayoutBuilder(
      builder: (context, box) {
        final column = (box.maxWidth - weekGutter) / columns;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Faint, across every day.
            Positioned(
              top: y - 0.75,
              left: weekGutter,
              right: 0,
              height: 1.5,
              child: ColoredBox(color: t.danger.withValues(alpha: 0.45)),
            ),
            // Bold over today.
            Positioned(
              key: const ValueKey('weekNowLine'),
              top: y - 1.5,
              left: weekGutter + column * todayIndex,
              width: column,
              height: 3,
              child: ColoredBox(color: t.danger),
            ),
            // The time, on a patch of page color that hides a nearby hour.
            Positioned(
              top: y,
              left: 0,
              width: weekGutter,
              child: FractionalTranslation(
                // Centred on the line, whatever the text size.
                translation: const Offset(0, -0.5),
                child: Semantics(
                  label: '${l10n.nowLabel} $time',
                  excludeSemantics: true,
                  child: ColoredBox(
                    color: t.background,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Center(
                        child: Container(
                          key: const ValueKey('weekNowTime'),
                          constraints: const BoxConstraints(
                            minHeight: _labelHeight,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.danger,
                            borderRadius: BorderRadius.circular(SelaRadii.pill),
                          ),
                          // onBrand: white on light red, navy on dark's pink.
                          child: Text(
                            time,
                            maxLines: 1,
                            style: SelaType.time(12, color: t.onBrand),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
