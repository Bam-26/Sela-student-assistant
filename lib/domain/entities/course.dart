import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// A course (subject). [colorIndex] indexes the 8-color course palette.
class Course extends Equatable {
  const Course({
    required this.id,
    required this.code,
    required this.title,
    this.lecturer,
    this.colorIndex = 0,
    this.isElective = false,
  });

  factory Course.fromJson(Map<String, Object?> json) => Course(
    id: json['id']! as String,
    code: json['code']! as String,
    title: json['title']! as String,
    lecturer: json['lecturer'] as String?,
    colorIndex: JsonX.readInt(json['colorIndex']) ?? 0,
    isElective: json['isElective'] as bool? ?? false,
  );

  final String id;
  final String code;
  final String title;
  final String? lecturer;
  final int colorIndex;
  final bool isElective;

  Course copyWith({
    String? id,
    String? code,
    String? title,
    Object? lecturer = unset,
    int? colorIndex,
    bool? isElective,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      lecturer: lecturer == unset ? this.lecturer : lecturer as String?,
      colorIndex: colorIndex ?? this.colorIndex,
      isElective: isElective ?? this.isElective,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'title': title,
    'lecturer': lecturer,
    'colorIndex': colorIndex,
    'isElective': isElective,
  };

  @override
  List<Object?> get props => [
    id,
    code,
    title,
    lecturer,
    colorIndex,
    isElective,
  ];
}
