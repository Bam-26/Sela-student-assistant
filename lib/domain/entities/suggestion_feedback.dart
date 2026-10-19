import 'package:equatable/equatable.dart';

import 'json_helpers.dart';
import 'time_types.dart';

/// What the user did with a suggestion.
enum SuggestionAction { accepted, later, dismissed }

/// A user reaction to a suggestion, so dismissed ones don't come back today.
class SuggestionFeedback extends Equatable {
  const SuggestionFeedback({
    required this.id,
    required this.date,
    required this.slotStartMinutes,
    required this.action,
    this.itemId,
  });

  factory SuggestionFeedback.fromJson(Map<String, Object?> json) =>
      SuggestionFeedback(
        id: json['id']! as String,
        date: JsonX.readDate(json['date'])!,
        slotStartMinutes: JsonX.readInt(json['slotStartMinutes'])!,
        itemId: json['itemId'] as String?,
        action: JsonX.readEnum(
          SuggestionAction.values,
          json['action'],
          SuggestionAction.dismissed,
        ),
      );

  final String id;
  final LocalDate date;
  final int slotStartMinutes;

  /// Null for suggestions without an item (meal, rest).
  final String? itemId;
  final SuggestionAction action;

  SuggestionFeedback copyWith({
    String? id,
    LocalDate? date,
    int? slotStartMinutes,
    Object? itemId = unset,
    SuggestionAction? action,
  }) {
    return SuggestionFeedback(
      id: id ?? this.id,
      date: date ?? this.date,
      slotStartMinutes: slotStartMinutes ?? this.slotStartMinutes,
      itemId: itemId == unset ? this.itemId : itemId as String?,
      action: action ?? this.action,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'date': date.toIso(),
    'slotStartMinutes': slotStartMinutes,
    'itemId': itemId,
    'action': action.name,
  };

  @override
  List<Object?> get props => [id, date, slotStartMinutes, itemId, action];
}
