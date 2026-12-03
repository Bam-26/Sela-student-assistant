import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/entities/time_types.dart';
import 'timeline_blocks.dart';

/// A class occurrence as a ticket in its course color: times on the stub,
/// the course name and "venue · code" on the body, and a stamp when the
/// class is cancelled, moved, in another room or a replacement. A class that
/// no longer happens here turns grey and is struck through. [big] marks the
/// next class, which stands a little taller.
class ClassBlock extends StatelessWidget {
  const ClassBlock({
    super.key,
    required this.occurrence,
    this.onTap,
    this.big = false,
  });

  final ClassOccurrence occurrence;
  final VoidCallback? onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final o = occurrence;
    final struck =
        o.status == OccurrenceStatus.cancelled ||
        o.status == OccurrenceStatus.movedAway;
    final fill = struck
        ? t.surfaceAlt
        : CoursePalette.colorAt(o.course.colorIndex);
    final on = struck ? t.inkMuted : CoursePalette.onColor(fill);
    final badge = classStatusBadge(l10n, t, o);
    // A room change shows the old room struck out before the new one.
    final oldVenue = o.status == OccurrenceStatus.venueChanged
        ? o.originalVenue
        : null;
    final detail = oldVenue != null
        ? null
        : classStatusDetail(context, l10n, o);
    final small = TextStyle(
      fontSize: big ? 15 : 13,
      fontWeight: FontWeight.w500,
      color: on,
      height: 1.2,
    );
    return Ticket(
      key: ValueKey(
        'class-${o.course.code}-${o.startMinutes}-${o.status.name}',
      ),
      fill: fill,
      tearColor: on.withValues(alpha: 0.55),
      // Same stub on every ticket, so the tear lines stay in one column.
      stubWidth: 68,
      minHeight: big ? 104 : 68,
      onTap: onTap,
      stub: TicketTime(
        time: MinutesOfDay.format(o.startMinutes),
        detail: l10n.classUntil(MinutesOfDay.format(o.endMinutes)),
        color: on,
        size: 22,
        struck: struck,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // The course name leads; the code sits small beside the venue.
          Text(
            o.course.title,
            maxLines: big ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: struckStyle(
              TextStyle(
                fontSize: big ? 16 : 15,
                fontWeight: FontWeight.w600,
                color: on,
                height: 1.2,
              ),
              struck,
              on,
            ),
          ),
          SizedBox(height: big ? SelaSpacing.sm : 2),
          // Venue on the left, the stamp thumped into the corner.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (oldVenue != null)
                        TextSpan(
                          text: '$oldVenue  ',
                          style: small.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: on.withValues(alpha: 0.75),
                          ),
                        ),
                      TextSpan(text: o.venue ?? l10n.venueTbc),
                      TextSpan(
                        text: ' · ${o.course.code}',
                        style: small.copyWith(
                          color: on.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                  // Plain text even on the next class, to keep the ticket light.
                  style: struckStyle(
                    TextStyle(
                      fontSize: big ? 16 : 14,
                      fontWeight: FontWeight.w600,
                      color: on,
                    ),
                    struck,
                    on,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: SelaSpacing.xs),
                badge,
              ],
            ],
          ),
          if (detail != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                detail,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: on,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The stamp of a cancelled / moved / room-changed / replacement class.
Widget? classStatusBadge(
  AppLocalizations l10n,
  SelaTokens t,
  ClassOccurrence occurrence,
) => switch (occurrence.status) {
  OccurrenceStatus.normal => null,
  OccurrenceStatus.cancelled => StatusBadge(label: l10n.badgeCancelled),
  OccurrenceStatus.movedAway ||
  OccurrenceStatus.movedHere => StatusBadge(label: l10n.badgeMoved),
  OccurrenceStatus.venueChanged => StatusBadge(label: l10n.badgeRoomChanged),
  OccurrenceStatus.extra => StatusBadge(
    label: l10n.badgeReplacement,
    color: SelaStamp.ink,
    angle: 0.05,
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
