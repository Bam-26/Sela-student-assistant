import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/inspiration_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/daily_inspiration.dart';
import '../providers.dart';

/// Today's quote or verse, under the date. Takes no room when there is none.
class InspirationLine extends ConsumerWidget {
  const InspirationLine({super.key});

  Future<void> _openZenQuotes() async {
    try {
      await launchUrl(
        Uri.parse(InspirationConfig.zenQuotesSite),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      debugPrint('Could not open ZenQuotes');
    }
  }

  static String _credit(DailyInspiration item) => switch (item.translation) {
    final t? => '${item.source} ($t)',
    null => item.source,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(todayInspirationProvider).value;
    if (item == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final credit = _credit(item);
    final muted = text.labelSmall?.copyWith(color: t.inkMuted);
    final frame = Container(
      key: const ValueKey('inspirationFrame'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        10,
        SelaSpacing.md,
        10,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: t.ink, width: 1.5),
        borderRadius: BorderRadius.circular(SelaRadii.pill),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.text,
            key: const ValueKey('inspirationText'),
            style: text.bodyMedium?.copyWith(
              color: t.ink,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          if (credit.isNotEmpty || item.fromZenQuotes)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SelaSpacing.sm,
                children: [
                  if (credit.isNotEmpty) Text(credit, style: muted),
                  if (item.fromZenQuotes)
                    Text(
                      l10n.inspirationZenCredit,
                      key: const ValueKey('inspirationCredit'),
                      style: muted?.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    return Padding(
      key: const ValueKey('inspirationLine'),
      padding: const EdgeInsets.only(top: SelaSpacing.lg),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The whole frame is the link target, so a compact credit row
          // does not require an invisible button spacer below its text.
          if (item.fromZenQuotes)
            Semantics(
              link: true,
              child: InkWell(
                onTap: _openZenQuotes,
                borderRadius: BorderRadius.circular(SelaRadii.pill),
                child: frame,
              ),
            )
          else
            frame,
          Positioned(
            top: -12,
            left: SelaSpacing.md,
            child: ExcludeSemantics(
              child: ColoredBox(
                color: t.background,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SelaSpacing.sm,
                  ),
                  child: Icon(
                    Icons.format_quote_rounded,
                    size: 24,
                    color: t.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
