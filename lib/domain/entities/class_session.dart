import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// A weekly recurring class slot of a course within a semester.
///
/// Times are minutes since midnight; weeks are academic weeks (inclusive).
class ClassSession extends Equatable {
  const ClassSession({
    required this.id,
    required this.courseId,
    required this.semesterId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    this.venue,
    this.weekStart = 1,
    this.weekEnd = 14,
  });

  factory ClassSession.fromJson(Map<String, Object?> json) => ClassSession(
    id: json['id']! as String,
    courseId: json['courseId']! as String,
    semesterId: json['semesterId']! as String,
    weekday: JsonX.readInt(json['weekday'])!,
    startMinutes: JsonX.readInt(json['startMinutes'])!,
    endMinutes: JsonX.readInt(json['endMinutes'])!,
    venue: json['venue'] as String?,
    weekStart: JsonX.readInt(json['weekStart']) ?? 1,
    weekEnd: JsonX.readInt(json['weekEnd']) ?? 14,
  );

  final String id;
  final String courseId;
  final String semesterId;

  /// ISO weekday: 1 = Monday … 7 = Sunday.
  final int weekday;
  final int startMinutes;
  final int endMinutes;

  /// Null when unknown ("Venue TBC").
  final String? venue;
  final int weekStart;
  final int weekEnd;

  ClassSession copyWith({
    String? id,
    String? courseId,
    String? semesterId,
    int? weekday,
    int? startMinutes,
    int? endMinutes,
    Object? venue = unset,
    int? weekStart,
    int? weekEnd,
  }) {
    return ClassSession(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      semesterId: semesterId ?? this.semesterId,
      weekday: weekday ?? this.weekday,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      venue: venue == unset ? this.venue : venue as String?,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'courseId': courseId,
    'semesterId': semesterId,
    'weekday': weekday,
    'startMinutes': startMinutes,
    'endMinutes': endMinutes,
    'venue': venue,
    'weekStart': weekStart,
    'weekEnd': weekEnd,
  };

  @override
  List<Object?> get props => [
    id,
    courseId,
    semesterId,
    weekday,
    startMinutes,
    endMinutes,
    venue,
    weekStart,
    weekEnd,
  ];
}
