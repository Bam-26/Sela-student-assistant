import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

class SettingsTicketSection extends StatelessWidget {
  const SettingsTicketSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.contentPadding = const EdgeInsets.all(13),
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  final EdgeInsetsGeometry contentPadding;
  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: t.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: t.ink),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: t.chrome,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: t.onChrome),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: SelaType.display(
                          17,
                          color: t.onChrome,
                          tracking: .8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const DashedLine(),
            Padding(
              padding: contentPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
