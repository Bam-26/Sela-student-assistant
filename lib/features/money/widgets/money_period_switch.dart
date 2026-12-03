import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/segment_switch.dart';
import '../../../domain/entities/app_settings.dart';

/// Week | Month at the top of Transactions. One tap switches the
/// transaction view.
class MoneyPeriodSwitch extends StatelessWidget {
  const MoneyPeriodSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.expand = false,
  });

  final MoneyPeriod value;
  final ValueChanged<MoneyPeriod> onChanged;

  /// Week and Month share the full width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentSwitch<MoneyPeriod>(
      values: MoneyPeriod.values,
      value: value,
      label: (p) => p == MoneyPeriod.week
          ? l10n.calendarWeekMode
          : l10n.calendarMonthMode,
      keyOf: (p) => 'moneySwitch-${p.name}',
      onChanged: onChanged,
      expand: expand,
    );
  }
}
