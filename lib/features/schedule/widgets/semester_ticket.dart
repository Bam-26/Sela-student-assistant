import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// Ticket framing shared only by the Timetable semester card and its editor.
class SemesterTicket extends StatelessWidget {
  const SemesterTicket({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.footer,
  });

  final String title;
  final Widget child;
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Material(
      color: t.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(3),
        side: BorderSide(color: t.ink),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: t.chrome,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                      color: t.onChrome,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        title,
                        style: SelaType.display(16, color: t.onChrome),
                      ),
                    ),
                    ?action,
                  ],
                ),
              ),
            ),
          ),
          const SemesterTear(),
          child,
          if (footer != null) ...[const SemesterTear(), footer!],
        ],
      ),
    );
  }
}

class SemesterTear extends StatelessWidget {
  const SemesterTear({super.key});
  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    Widget notch() => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: t.background,
        shape: BoxShape.circle,
        border: Border.all(color: t.ink),
      ),
    );
    return SizedBox(
      height: 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: PerforationPainter(color: t.line)),
          ),
          Positioned(left: -7, top: -6, child: notch()),
          Positioned(right: -7, top: -6, child: notch()),
        ],
      ),
    );
  }
}
