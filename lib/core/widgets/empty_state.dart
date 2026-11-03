import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'sela_mascot.dart';

/// Mascot + one line (+ optional action), centered. Used by empty screens.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.action,
  });

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SelaSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SelaMascot(
              mood: SelaMood.shy,
              size: SelaMascotSize.onboarding,
            ),
            const SizedBox(height: SelaSpacing.xl),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: t.inkMuted),
            ),
            if (action != null) ...[
              const SizedBox(height: SelaSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
