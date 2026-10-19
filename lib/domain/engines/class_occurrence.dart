import 'package:equatable/equatable.dart';

import '../entities/class_exception.dart';
import '../entities/class_session.dart';
import '../entities/course.dart';
import '../entities/time_types.dart';

/// How a class occurrence relates to its regular schedule.
enum OccurrenceStatus {
  /// Happens as scheduled.
  normal,

  /// Cancelled this time (shown struck-through, not busy).
  cancelled,

  /// Rescheduled to another date/time; this is the original slot (shown
  /// struck-through, not busy). See [ClassOccurrence.exception] for the new value.
  movedAway,

  /// The new slot of a rescheduled class.
  movedHere,

  /// Happens as scheduled but in another room.
  venueChanged,

  /// An extra (replacement) class that is not part of the weekly schedule.
  extra,
}

/// One concrete class on one date, after applying exceptions.
class ClassOccurrence extends Equatable {
  const ClassOccurrence({
    required this.course,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    required this.status,
    this.session,
    this.venue,
    this.originalDate,
    this.originalStartMinutes,
    this.originalEndMinutes,
    this.originalVenue,
    this.exception,
  });

  final Course course;

  /// Null for extra classes not tied to a weekly session.
  final ClassSession? session;
  final LocalDate date;
  final int startMinutes;
  final int endMinutes;

  /// Null when unknown ("Venue TBC").
  final String? venue;
  final OccurrenceStatus status;

  /// For [OccurrenceStatus.movedHere] / [OccurrenceStatus.venueChanged]: the
  /// regular slot this replaces (for "moved from …" display).
  final LocalDate? originalDate;
  final int? originalStartMinutes;
  final int? originalEndMinutes;
  final String? originalVenue;

  /// The exception that produced this status (null for normal occurrences).
  final ClassException? exception;

  String? get exceptionId => exception?.id;

  /// Cancelled and moved-away occurrences are displayed but free the time.
  bool get isBusy =>
      status != OccurrenceStatus.cancelled &&
      status != OccurrenceStatus.movedAway;

  DateTime get start => date.toDateTime(startMinutes);
  DateTime get end => date.toDateTime(endMinutes);
  int get durationMinutes => endMinutes - startMinutes;

  @override
  List<Object?> get props => [
    course,
    session,
    date,
    startMinutes,
    endMinutes,
    venue,
    status,
    originalDate,
    originalStartMinutes,
    originalEndMinutes,
    originalVenue,
    exception,
  ];

  @override
  String toString() =>
      'ClassOccurrence(${course.code} ${date.toIso()} '
      '${MinutesOfDay.format(startMinutes)}–${MinutesOfDay.format(endMinutes)} '
      '${venue ?? 'TBC'} ${status.name})';
}
