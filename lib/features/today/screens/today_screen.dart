import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/greeting.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/sela_mascot.dart';

/// Today tab. For now: greeting header + empty state.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider).now();
    final mood = SelaMood.forTime(now);
    final name = ref.watch(settingsProvider).value?.name;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    final t = SelaTokens.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.xl,
                SelaSpacing.xl,
                SelaSpacing.xl,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greetingFor(l10n, now, name: name),
                          style: text.titleMedium?.copyWith(color: t.inkMuted),
                        ),
                        const SizedBox(height: SelaSpacing.xs),
                        Text(
                          DateFormat.MMMMEEEEd(locale).format(now),
                          style: text.displaySmall,
                        ),
                      ],
                    ),
                  ),
                  SelaMascot(mood: mood, size: SelaMascotSize.card),
                ],
              ),
            ),
            Expanded(
              child: EmptyState(message: l10n.emptyToday, mood: mood),
            ),
          ],
        ),
      ),
    );
  }
}
