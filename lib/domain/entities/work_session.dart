import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// Planned work on a task. Finishing a session does not finish the task.
class WorkSession extends Equatable {
  const WorkSession({
    required this.id,
    required this.startAt,
    required this.endAt,
    this.done = false,
  });

  factory WorkSession.fromJson(Map<String, Object?> json) {
    final session = WorkSession(
      id: json['id']! as String,
      startAt: JsonX.readInstantRequired(json['startAt']),
      endAt: JsonX.readInstantRequired(json['endAt']),
      done: json['done'] as bool? ?? false,
    );
    if (session.id.isEmpty || !session.endAt.isAfter(session.startAt)) {
      throw const FormatException('Invalid work session');
    }
    return session;
  }

  final String id;
  final DateTime startAt, endAt;
  final bool done;
  WorkSession copyWith({DateTime? startAt, DateTime? endAt, bool? done}) =>
      WorkSession(
        id: id,
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        done: done ?? this.done,
      );
  Map<String, Object?> toJson() => {
    'id': id,
    'startAt': JsonX.instant(startAt),
    'endAt': JsonX.instant(endAt),
    'done': done,
  };
  @override
  List<Object?> get props => [id, startAt, endAt, done];
}
