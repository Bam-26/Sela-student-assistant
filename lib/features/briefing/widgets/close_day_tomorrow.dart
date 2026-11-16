import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/engines/close_day.dart';
import '../../../domain/entities/time_types.dart';
import '../../today/widgets/class_block.dart';
import '../../today/widgets/timeline_blocks.dart';

/// Rows shown before "See tomorrow" is the only way to see the rest.
const closeDayTomorrowRows = 6;

/// Section titles in the sheet.
TextStyle? closeDaySectionStyle(BuildContext context) => SelaType.display(
  18,
  color: SelaTokens.of(context).inkMuted,
  weight: FontWeight.w600,
  tracking: 0.8,
);

/// Tomorrow as a list: time, then a block in the timeline's style.
class CloseDayTomorrow extends StatelessWidget {
  const CloseDayTomorrow({
    super.key,
    required this.date,
    required this.rows,
    required this.onSeeTomorrow,
  });

  final LocalDate date;
  final List<TomorrowRow> rows;
  final VoidCallback onSeeTomorrow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: SelaSpacing.xl),
        Text(
          l10n.closeDayTomorrowOn(Fmt.date(context, date)),
          key: const ValueKey('closeDayTomorrow'),
          style: closeDaySectionStyle(context),
        ),
        const SizedBox(height: SelaSpacing.sm),
        if (rows.isEmpty)
          Row(
            key: const ValueKey('closeDayFreeTomorrow'),
            children: [
              const SelaMascot(
                mood: SelaMood.night,
                size: SelaMascotSize.inline,
                animate: false,
              ),
              const SizedBox(width: SelaSpacing.sm),
              Expanded(
                child: Text(
                  l10n.closeDayFreeTomorrow,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.inkMuted),
                ),
              ),
            ],
          )
        else ...[
          for (final row in rows.take(closeDayTomorrowRows))
            _TomorrowLine(row: row),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const ValueKey('closeDaySeeTomorrow'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: onSeeTomorrow,
              child: Text(l10n.closeDaySeeTomorrow),
            ),
          ),
        ],
      ],
    );
  }
}

class _TomorrowLine extends StatelessWidget {
  const _TomorrowLine({required this.row});

  final TomorrowRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final minutes = row.minutes;
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              // Fixed in text units, so "Seharian" still fits at scale 1.3.
              width: MediaQuery.textScalerOf(context).scale(56),
              child: Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.sm),
                child: Text(
                  minutes == null
                      ? l10n.closeDayAllDay
                      : MinutesOfDay.format(minutes),
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: t.inkMuted),
                ),
              ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: switch (row) {
                TomorrowClass(:final occurrence) => _ClassLine(occurrence),
                TomorrowEvent(:final item) => _IconLine(
                  key: ValueKey('closeDayRow-${item.id}'),
                  color: t.brand,
                  fill: t.brandSoft,
                  icon: Icons.event_outlined,
                  title: item.title,
                  meta: item.location,
                ),
                TomorrowTask(:final item, :final overdue) => _IconLine(
                  key: ValueKey('closeDayRow-${item.id}'),
                  color: overdue ? t.danger : t.sunny,
                  fill: t.surface,
                  icon: item.dueAt == null
                      ? Icons.check_circle_outline
                      : Icons.flag_outlined,
                  title: item.title,
                  badge: item.dueAt == null
                      ? null
                      : StatusBadge(
                          label: overdue
                              ? l10n.dueOverdue
                              : l10n.reasonDueTomorrow,
                          // Stamps sit on a white patch in both themes.
                          color: overdue ? SelaStamp.red : SelaStamp.ink,
                        ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassLine extends StatelessWidget {
  const _ClassLine(this.occurrence);

  final ClassOccurrence occurrence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final o = occurrence;
    final struck =
        o.status == OccurrenceStatus.cancelled ||
        o.status == OccurrenceStatus.movedAway;
    final badge = classStatusBadge(l10n, t, o);
    final detail = classStatusDetail(context, l10n, o);
    final venue = Text(
      o.venue ?? l10n.venueTbc,
      style: struckStyle(
        text.bodySmall?.copyWith(color: t.inkMuted),
        struck,
        t.inkMuted,
      ),
    );
    return TintedBlock(
      key: ValueKey('closeDayRow-${o.course.code}-${o.startMinutes}'),
      color: CoursePalette.colorAt(o.course.colorIndex),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${o.course.code} · ${o.course.title}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: struckStyle(
              text.titleSmall?.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
              struck,
              t.inkMuted,
            ),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: SelaSpacing.sm,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [venue, ?badge],
          ),
          if (detail != null)
            Text(
              detail,
              style: text.bodySmall?.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// An event or a task: icon, title, then a meta line or a chip.
class _IconLine extends StatelessWidget {
  const _IconLine({
    super.key,
    required this.color,
    required this.fill,
    required this.icon,
    required this.title,
    this.meta,
    this.badge,
  });

  final Color color;
  final Color fill;
  final IconData icon;
  final String title;
  final String? meta;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final meta = this.meta;
    return TintedBlock(
      color: color,
      fill: fill,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: t.inkMuted),
          const SizedBox(width: SelaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (meta != null && meta.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      meta,
                      style: text.bodySmall?.copyWith(color: t.inkMuted),
                    ),
                  ),
                if (badge case final badge?)
                  Padding(
                    padding: const EdgeInsets.only(top: SelaSpacing.xs),
                    child: badge,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
