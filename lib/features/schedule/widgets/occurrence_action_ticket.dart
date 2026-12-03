import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// One "this week only" action as a small ticket: a navy stub holding the
/// icon, a tear line, then the action and a one-line hint. [danger] prints
/// the stub, outline and text in the danger color (Cancel).
class OccurrenceActionTicket extends StatelessWidget {
  const OccurrenceActionTicket({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final accent = danger ? t.danger : t.ink;
    return Ticket(
      fill: t.surface,
      stubColor: danger ? t.danger : t.chrome,
      stubWidth: 52,
      minHeight: 56,
      radius: SelaRadii.block,
      tearColor: t.line,
      side: BorderSide(color: accent, width: 1.5),
      onTap: onTap,
      // onBrand is white on light and navy on dark: readable on both dangers.
      stub: Icon(icon, size: 22, color: danger ? t.onBrand : t.onChrome),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: SelaType.display(17, color: accent)),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(
              fontSize: 13,
              height: 1.25,
              color: danger ? t.danger : t.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
