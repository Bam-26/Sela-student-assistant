import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/ai_providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';

/// ElevenLabs quota under the Voice AI row: a meter, then the credits left
/// (the account's own number). Once Sela has measured what a clip costs,
/// it also shows "≈ N min left" with a note that this is an estimate.
/// Nothing for other engines or when the quota can't be read.
class VoiceQuotaLine extends ConsumerWidget {
  const VoiceQuotaLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quota = ref.watch(voiceQuotaProvider).value;
    if (quota == null || quota.limit <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rate = ref.watch(voiceStatusProvider).creditsPerSecond;
    final small = TextStyle(fontSize: 12.5, color: t.inkMuted);
    final reset = quota.resetAt;
    final left = rate == null || rate <= 0
        ? l10n.aiQuotaCredits(
            NumberFormat.decimalPattern(locale).format(quota.left),
          )
        : l10n.aiQuotaMinutes((quota.left / rate / 60).floor());
    return Padding(
      key: const ValueKey('voiceQuota'),
      padding: const EdgeInsets.only(top: SelaSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (quota.used / quota.limit).clamp(0, 1).toDouble(),
              minHeight: 5,
              backgroundColor: t.line,
              color: quota.left == 0 ? t.danger : t.chrome,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Flexible(
                child: Text(
                  reset == null
                      ? left
                      : '$left · ${l10n.aiQuotaResets(DateFormat.MMMd(locale).format(reset))}',
                  style: small,
                ),
              ),
              if (rate != null && rate > 0)
                Tooltip(
                  message: l10n.aiQuotaEstimate,
                  triggerMode: TooltipTriggerMode.tap,
                  showDuration: const Duration(seconds: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(SelaSpacing.xs),
                    child: Icon(
                      Icons.info_outline,
                      size: 16,
                      color: t.inkMuted,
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
