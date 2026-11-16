import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/time_types.dart';

/// Today-style header for any date: the year, the big date,
/// "Week N · Mon" (or the full weekday outside teaching weeks), the mascot.
class DateHeader extends StatelessWidget {
  const DateHeader({
    super.key,
    required this.date,
    required this.mood,
    this.week,
  });

  final LocalDate date;
  final SelaMood mood;
  final int? week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    final t = SelaTokens.of(context);
    final w = week;
    final dt = date.toDateTime();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.y(locale).format(dt),
                style: SelaType.mono(13, color: t.inkMuted),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat.MMMMd(locale).format(dt),
                key: const ValueKey('dayHeaderDate'),
                style: text.displaySmall,
              ),
              const SizedBox(height: 2),
              Text(
                w == null
                    ? Fmt.weekday(context, date.weekday, short: false)
                    : l10n.weekLabel(w, Fmt.weekday(context, date.weekday)),
                style: SelaType.display(
                  18,
                  color: t.inkMuted,
                  weight: FontWeight.w600,
                  tracking: 1,
                ),
              ),
            ],
          ),
        ),
        SelaMascot(mood: mood, size: SelaMascotSize.card),
      ],
    );
  }
}
