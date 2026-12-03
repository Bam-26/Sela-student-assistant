import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';

/// The top of Tasks: open, undated and overdue counts printed on receipt
/// paper, like Money's totals. Overdue turns red when there are any.
class TaskSummaryReceipt extends StatelessWidget {
  const TaskSummaryReceipt({
    super.key,
    required this.open,
    required this.undated,
    required this.overdue,
  });

  final int open;
  final int undated;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    Widget tear() => SizedBox(
      width: SelaSpacing.lg,
      child: CustomPaint(
        painter: PerforationPainter(color: t.line, vertical: true),
      ),
    );
    return ReceiptPaper(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Count(
                key: const ValueKey('taskCount-open'),
                label: l10n.inboxOpen,
                count: open,
              ),
            ),
            tear(),
            Expanded(
              child: _Count(
                key: const ValueKey('taskCount-undated'),
                label: l10n.inboxNoDate,
                count: undated,
              ),
            ),
            tear(),
            Expanded(
              child: _Count(
                key: const ValueKey('taskCount-overdue'),
                label: l10n.inboxOverdue,
                count: overdue,
                alert: overdue > 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    super.key,
    required this.label,
    required this.count,
    this.alert = false,
  });

  final String label;
  final int count;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      container: true,
      label: '$label $count',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SelaType.display(
              14,
              color: t.inkMuted,
              weight: FontWeight.w600,
              tracking: 0.8,
            ),
          ),
          const SizedBox(height: SelaSpacing.xs),
          Text(
            '$count',
            maxLines: 1,
            style: SelaType.time(32, color: alert ? t.danger : t.ink),
          ),
        ],
      ),
    );
  }
}
