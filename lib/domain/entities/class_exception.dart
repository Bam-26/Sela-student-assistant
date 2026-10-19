import 'package:equatable/equatable.dart';

import 'json_helpers.dart';
import 'time_types.dart';

/// What happened to one class occurrence.
enum ClassExceptionKind { cancelled, rescheduled, venueChanged, extra }

/// A change to ONE class occurrence, or an extra (replacement) class.
///
/// [date] is the local date of the ORIGINAL occurrence; for
/// [ClassExceptionKind.extra] it is the date of the extra class (and
/// [sessionId] is usually null).
class ClassException extends Equatable {
  const ClassException({
    required this.id,
    required this.courseId,
    required this.date,
    required this.kind,
    this.sessionId,
    this.newDate,
    this.newStartMinutes,
    this.newEndMinutes,
    this.newVenue,
    this.note,
  });

  factory ClassException.fromJson(Map<String, Object?> json) => ClassException(
    id: json['id']! as String,
    sessionId: json['sessionId'] as String?,
    courseId: json['courseId']! as String,
    date: JsonX.readDate(json['date'])!,
    kind: JsonX.readEnum(
      ClassExceptionKind.values,
      json['kind'],
      ClassExceptionKind.cancelled,
    ),
    newDate: JsonX.readDate(json['newDate']),
    newStartMinutes: JsonX.readInt(json['newStartMinutes']),
    newEndMinutes: JsonX.readInt(json['newEndMinutes']),
    newVenue: json['newVenue'] as String?,
    note: json['note'] as String?,
  );

  final String id;
  final String? sessionId;
  final String courseId;
  final LocalDate date;
  final ClassExceptionKind kind;
  final LocalDate? newDate;
  final int? newStartMinutes;
  final int? newEndMinutes;
  final String? newVenue;
  final String? note;

  ClassException copyWith({
    String? id,
    Object? sessionId = unset,
    String? courseId,
    LocalDate? date,
    ClassExceptionKind? kind,
    Object? newDate = unset,
    Object? newStartMinutes = unset,
    Object? newEndMinutes = unset,
    Object? newVenue = unset,
    Object? note = unset,
  }) {
    return ClassException(
      id: id ?? this.id,
      sessionId: sessionId == unset ? this.sessionId : sessionId as String?,
      courseId: courseId ?? this.courseId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      newDate: newDate == unset ? this.newDate : newDate as LocalDate?,
      newStartMinutes: newStartMinutes == unset
          ? this.newStartMinutes
          : newStartMinutes as int?,
      newEndMinutes: newEndMinutes == unset
          ? this.newEndMinutes
          : newEndMinutes as int?,
      newVenue: newVenue == unset ? this.newVenue : newVenue as String?,
      note: note == unset ? this.note : note as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'sessionId': sessionId,
    'courseId': courseId,
    'date': date.toIso(),
    'kind': kind.name,
    'newDate': JsonX.date(newDate),
    'newStartMinutes': newStartMinutes,
    'newEndMinutes': newEndMinutes,
    'newVenue': newVenue,
    'note': note,
  };

  @override
  List<Object?> get props => [
    id,
    sessionId,
    courseId,
    date,
    kind,
    newDate,
    newStartMinutes,
    newEndMinutes,
    newVenue,
    note,
  ];
}
