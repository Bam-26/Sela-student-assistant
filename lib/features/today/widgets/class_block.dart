import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/entities/time_types.dart';
import 'timeline_blocks.dart';

/// A class occurrence: course tint, code · title, time · venue, and a badge
/// for cancelled / moved / room-changed / replacement classes.
class ClassBlock extends StatelessWidget {
  const ClassBlock({super.key, required this.occurrence, this.onTap});

  final ClassOccurrence occurrence;
  final VoidCallback? onTap;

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
    return TintedBlock(
      key: ValueKey(
        'class-${o.course.code}-${o.startMinutes}-${o.status.name}',
      ),
      color: CoursePalette.colorAt(o.course.colorIndex),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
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
              ),
              if (badge != null) ...[
                const SizedBox(width: SelaSpacing.sm),
                badge,
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${Fmt.timeRange(o.startMinutes, o.endMinutes)} · '
            '${o.venue ?? l10n.venueTbc}',
            style: struckStyle(
              text.bodySmall?.copyWith(color: t.inkMuted),
              struck,
              t.inkMuted,
            ),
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

/// The badge of a cancelled / moved / room-changed / replacement class.
Widget? classStatusBadge(
  AppLocalizations l10n,
  SelaTokens t,
  ClassOccurrence occurrence,
) => switch (occurrence.status) {
  OccurrenceStatus.normal => null,
  OccurrenceStatus.cancelled => StatusBadge(
    label: l10n.badgeCancelled,
    color: t.danger,
  ),
  OccurrenceStatus.movedAway || OccurrenceStatus.movedHere => StatusBadge(
    label: l10n.badgeMoved,
    color: t.warning,
  ),
  OccurrenceStatus.venueChanged => StatusBadge(
    label: l10n.badgeRoomChanged,
    color: t.warning,
  ),
  OccurrenceStatus.extra => StatusBadge(
    label: l10n.badgeReplacement,
    color: t.brand,
  ),
};

/// "Moved to …", "Moved from …" or "Usually …", when there is one.
String? classStatusDetail(
  BuildContext context,
  AppLocalizations l10n,
  ClassOccurrence o,
) {
  switch (o.status) {
    case OccurrenceStatus.movedAway:
      final e = o.exception;
      if (e == null) return null;
      final date = e.newDate ?? o.date;
      final start = e.newStartMinutes ?? o.startMinutes;
      final venue = e.newVenue ?? o.venue;
      final when =
          '${Fmt.date(context, date)} ${MinutesOfDay.format(start)}'
          '${venue == null ? '' : ' · $venue'}';
      return l10n.movedTo(when);
    case OccurrenceStatus.movedHere:
      final date = o.originalDate;
      final start = o.originalStartMinutes;
      if (date == null) return null;
      final when =
          '${Fmt.date(context, date)}'
          '${start == null ? '' : ' ${MinutesOfDay.format(start)}'}';
      return l10n.movedFrom(when);
    case OccurrenceStatus.venueChanged:
      final venue = o.originalVenue;
      return venue == null ? null : l10n.roomChangedFrom(venue);
    case OccurrenceStatus.normal:
    case OccurrenceStatus.cancelled:
    case OccurrenceStatus.extra:
      return null;
  }
}
