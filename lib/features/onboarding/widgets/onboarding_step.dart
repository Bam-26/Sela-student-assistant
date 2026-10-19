import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';

/// Layout of one onboarding page: mascot, title, optional body, content.
class OnboardingStep extends StatelessWidget {
  const OnboardingStep({
    super.key,
    required this.title,
    required this.mood,
    this.body,
    this.child,
    this.bigMascot = false,
  });

  final String title;
  final String? body;
  final Widget? child;
  final SelaMood mood;
  final bool bigMascot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = SelaTokens.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SelaSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelaMascot(
            mood: mood,
            size: bigMascot ? SelaMascotSize.onboarding : SelaMascotSize.card,
          ),
          const SizedBox(height: SelaSpacing.lg),
          Text(title, style: text.headlineSmall),
          if (body != null) ...[
            const SizedBox(height: SelaSpacing.sm),
            Text(body!, style: text.bodyLarge?.copyWith(color: t.inkMuted)),
          ],
          if (child != null) ...[
            const SizedBox(height: SelaSpacing.xl),
            child!,
          ],
        ],
      ),
    );
  }
}

/// Row of dots; the current one is a wider brand-colored pill.
class ProgressDots extends StatelessWidget {
  const ProgressDots({
    super.key,
    required this.count,
    required this.index,
    required this.label,
  });

  final int count;
  final int index;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: reduce
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == index ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i <= index ? t.brand : t.line,
                  borderRadius: BorderRadius.circular(SelaRadii.pill),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
