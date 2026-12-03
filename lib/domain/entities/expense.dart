import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// Expense categories inferred by the parser (SPEC F6) or picked by the user.
/// Spending categories, in the order pickers show them. Stored by name,
/// so new values need no migration; unknown names read as [other].
enum ExpenseCategory {
  food,
  drink,
  transport,
  shopping,
  bills,
  entertainment,
  other,
}

/// Whether a money entry went out or came in.
enum MoneyKind { expense, income }

/// One logged money entry, spending unless [kind] says income. Money is
/// integer minor units (sen/cents).
class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.spentAt,
    required this.createdAt,
    this.category = ExpenseCategory.other,
    this.note,
    this.kind = MoneyKind.expense,
  });

  factory Expense.fromJson(Map<String, Object?> json) => Expense(
    id: json['id']! as String,
    amountMinor: JsonX.readInt(json['amountMinor'])!,
    currency: json['currency']! as String,
    category: JsonX.readEnum(
      ExpenseCategory.values,
      json['category'],
      ExpenseCategory.other,
    ),
    note: json['note'] as String?,
    spentAt: JsonX.readInstantRequired(json['spentAt']),
    createdAt: JsonX.readInstantRequired(json['createdAt']),
    // Older backups have no kind: everything in them was spending.
    kind: JsonX.readEnum(MoneyKind.values, json['kind'], MoneyKind.expense),
  );

  final String id;
  final int amountMinor;

  /// Currency code (MYR, IDR, …) or free text.
  final String currency;
  final ExpenseCategory category;
  final String? note;
  final DateTime spentAt;
  final DateTime createdAt;
  final MoneyKind kind;

  bool get isIncome => kind == MoneyKind.income;

  Expense copyWith({
    String? id,
    int? amountMinor,
    String? currency,
    ExpenseCategory? category,
    Object? note = unset,
    DateTime? spentAt,
    DateTime? createdAt,
    MoneyKind? kind,
  }) {
    return Expense(
      id: id ?? this.id,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      note: note == unset ? this.note : note as String?,
      spentAt: spentAt ?? this.spentAt,
      createdAt: createdAt ?? this.createdAt,
      kind: kind ?? this.kind,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'amountMinor': amountMinor,
    'currency': currency,
    'category': category.name,
    'note': note,
    'spentAt': JsonX.instant(spentAt),
    'createdAt': JsonX.instant(createdAt),
    'kind': kind.name,
  };

  @override
  List<Object?> get props => [
    id,
    amountMinor,
    currency,
    category,
    note,
    spentAt,
    createdAt,
    kind,
  ];
}
