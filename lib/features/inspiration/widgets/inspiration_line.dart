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
    } on Object catch (e) {
      debugPrint('Could not open ZenQuotes: $e');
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
    return Padding(
      key: const ValueKey('inspirationLine'),
      padding: const EdgeInsets.only(top: SelaSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.text,
            key: const ValueKey('inspirationText'),
            style: text.bodySmall?.copyWith(color: t.inkMuted),
          ),
          if (credit.isNotEmpty || item.fromZenQuotes)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: SelaSpacing.sm,
              children: [
                if (credit.isNotEmpty) Text(credit, style: muted),
                if (item.fromZenQuotes)
                  TextButton(
                    key: const ValueKey('inspirationCredit'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(48, 32),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    onPressed: _openZenQuotes,
                    child: Text(
                      l10n.inspirationZenCredit,
                      style: muted?.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
