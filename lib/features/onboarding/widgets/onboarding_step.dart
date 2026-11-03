import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';

/// Layout of one onboarding page: mascot, title, optional body, content.
/// Top-aligned and scrollable.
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

/// One question on a page: label, optional helper text, the field.
class OnboardingQuestion extends StatelessWidget {
  const OnboardingQuestion({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final String? helper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = SelaTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: text.titleSmall),
          if (helper != null) ...[
            const SizedBox(height: SelaSpacing.xs),
            Text(
              helper!,
              style: text.labelMedium?.copyWith(
                color: t.inkMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
          const SizedBox(height: SelaSpacing.md),
          child,
        ],
      ),
    );
  }
}

/// Two fields side by side, equally wide and tall.
class FieldPair extends StatelessWidget {
  const FieldPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: first),
        const SizedBox(width: SelaSpacing.md),
        Expanded(child: second),
      ],
    ),
  );
}

/// "Step 2 of 4" + a segment bar; [label] is also the semantic label.
class StepProgress extends StatelessWidget {
  const StepProgress({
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
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: SelaSpacing.xs),
              Expanded(
                child: AnimatedContainer(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= index ? t.brand : t.line,
                    borderRadius: BorderRadius.circular(SelaRadii.pill),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
