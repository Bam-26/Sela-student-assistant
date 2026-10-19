import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// The user's "My Rules" markdown note (single document).
class RulesDoc extends Equatable {
  const RulesDoc({required this.markdown, required this.updatedAt});

  factory RulesDoc.fromJson(Map<String, Object?> json) => RulesDoc(
    markdown: json['markdown'] as String? ?? '',
    updatedAt: JsonX.readInstantRequired(json['updatedAt']),
  );

  final String markdown;
  final DateTime updatedAt;

  RulesDoc copyWith({String? markdown, DateTime? updatedAt}) => RulesDoc(
    markdown: markdown ?? this.markdown,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toJson() => {
    'markdown': markdown,
    'updatedAt': JsonX.instant(updatedAt),
  };

  @override
  List<Object?> get props => [markdown, updatedAt];
}
