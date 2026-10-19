import 'package:equatable/equatable.dart';

import 'json_helpers.dart';
import 'time_types.dart';

/// An academic semester. Week numbering is computed by the academic-week
/// engine from [week1Monday] and [breakWeeks].
class Semester extends Equatable {
  const Semester({
    required this.id,
    required this.name,
    required this.week1Monday,
    this.weekCount = 14,
    this.breakWeeks = const [],
    this.isActive = false,
  });

  factory Semester.fromJson(Map<String, Object?> json) => Semester(
    id: json['id']! as String,
    name: json['name']! as String,
    week1Monday: JsonX.readDate(json['week1Monday'])!,
    weekCount: JsonX.readInt(json['weekCount']) ?? 14,
    breakWeeks: JsonX.readInts(json['breakWeeks']),
    isActive: json['isActive'] as bool? ?? false,
  );

  final String id;
  final String name;

  /// Monday of academic week 1.
  final LocalDate week1Monday;

  /// Number of teaching weeks (break weeks not counted).
  final int weekCount;

  /// Calendar-week indexes (1 = the week of [week1Monday]) that are breaks.
  final List<int> breakWeeks;
  final bool isActive;

  Semester copyWith({
    String? id,
    String? name,
    LocalDate? week1Monday,
    int? weekCount,
    List<int>? breakWeeks,
    bool? isActive,
  }) {
    return Semester(
      id: id ?? this.id,
      name: name ?? this.name,
      week1Monday: week1Monday ?? this.week1Monday,
      weekCount: weekCount ?? this.weekCount,
      breakWeeks: breakWeeks ?? this.breakWeeks,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'week1Monday': week1Monday.toIso(),
    'weekCount': weekCount,
    'breakWeeks': breakWeeks,
    'isActive': isActive,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    week1Monday,
    weekCount,
    breakWeeks,
    isActive,
  ];
}
