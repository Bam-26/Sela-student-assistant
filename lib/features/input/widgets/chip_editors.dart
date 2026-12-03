import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/sela_time_picker.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/parsing/money_parser.dart';
import '../../../domain/parsing/parse_outcome.dart';
import '../../../domain/parsing/parse_result.dart';
import 'course_picker_sheet.dart';

// Labels and small pickers used by the smart-input preview card.

String parseTypeLabel(AppLocalizations l10n, ParseType type) => switch (type) {
  ParseType.task => l10n.typeTask,
  ParseType.event => l10n.typeEvent,
  ParseType.note => l10n.typeNote,
  ParseType.someday => l10n.typeSomeday,
  ParseType.expense => l10n.typeExpense,
  ParseType.income => l10n.typeIncome,
  ParseType.classExtra => l10n.typeClassExtra,
  ParseType.classCancel => l10n.typeClassCancel,
};

IconData parseTypeIcon(ParseType type) => switch (type) {
  ParseType.task => Icons.check_circle_outline,
  ParseType.event => Icons.event_outlined,
  ParseType.note => Icons.sticky_note_2_outlined,
  ParseType.someday => Icons.lightbulb_outline,
  ParseType.expense => Icons.payments_outlined,
  ParseType.income => Icons.savings_outlined,
  ParseType.classExtra => Icons.school_outlined,
  ParseType.classCancel => Icons.event_busy_outlined,
};

String categoryLabel(AppLocalizations l10n, ExpenseCategory c) => switch (c) {
  ExpenseCategory.food => l10n.categoryFood,
  ExpenseCategory.drink => l10n.categoryDrink,
  ExpenseCategory.transport => l10n.categoryTransport,
  ExpenseCategory.shopping => l10n.categoryShopping,
  ExpenseCategory.bills => l10n.categoryBills,
  ExpenseCategory.entertainment => l10n.categoryEntertainment,
  ExpenseCategory.other => l10n.categoryOther,
};

String problemText(AppLocalizations l10n, ParseProblem p) => switch (p) {
  ParseProblem.needsTitle => l10n.problemNeedsTitle,
  ParseProblem.needsTime => l10n.problemNeedsTime,
  ParseProblem.needsAmount => l10n.problemNeedsAmount,
  ParseProblem.needsIncomeAmount => l10n.problemNeedsIncomeAmount,
  ParseProblem.needsCourse => l10n.problemNeedsCourse,
  ParseProblem.noClass => l10n.problemNoClass,
  ParseProblem.invalidRepeat => l10n.repeatInvalid,
  ParseProblem.needsChangeTarget => l10n.problemChangeTarget,
  ParseProblem.needsTaskTimePurpose =>
    l10n.localeName.startsWith('id')
        ? 'Mau mengubah deadline atau sesi pengerjaan? Tulis "deadline" atau buka sesi di Edit.'
        : 'Change the deadline or a work session? Say "deadline", or open the session in Edit.',
  ParseProblem.workConflict =>
    l10n.localeName.startsWith('id')
        ? 'Sesi ini bentrok. Pilih Edit untuk meninjau tanggal dan jam.'
        : 'This session overlaps another schedule. Choose Edit to review its date and time.',
  ParseProblem.workAfterDeadline =>
    l10n.localeName.startsWith('id')
        ? 'Sesi ini berakhir setelah deadline. Pilih Edit untuk meninjaunya.'
        : 'This session ends after the deadline. Choose Edit to review it.',
};

/// Minor units as editable text (`12.50`, `15000`).
String amountToText(int minor, String currency) {
  final decimals = currencyDecimals(currency);
  var scale = 1;
  for (var i = 0; i < decimals; i++) {
    scale *= 10;
  }
  return (minor / scale).toStringAsFixed(decimals);
}

/// Minor units from a typed amount (`12.50`, `15.000`), or null.
int? amountFromText(String text, String currency) {
  final value = parseAmount(text.trim());
  if (value == null) return null;
  var scale = 1;
  for (var i = 0; i < currencyDecimals(currency); i++) {
    scale *= 10;
  }
  final minor = (value * scale).round();
  return minor > 0 ? minor : null;
}

/// A bottom sheet listing [values]; returns the picked one.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T? current,
  required String Function(T) label,
  IconData Function(T)? icon,
  required String Function(T) keyOf,
}) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  builder: (context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        for (final v in values)
          ListTile(
            key: ValueKey('pick-${keyOf(v)}'),
            leading: icon == null ? null : Icon(icon(v)),
            title: Text(label(v)),
            trailing: v == current ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, v),
          ),
      ],
    ),
  ),
);

/// The course picker; returns the course, or `''` for "no course"
/// (null = dismissed).
Future<String?> pickCourse(
  BuildContext context,
  List<Course> courses,
  String? currentId,
) => showCoursePickerSheet(context, courses, currentId);

/// A one-field text dialog. Returns the text (null = cancelled).
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  TextInputType? keyboardType,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      _TextDialog(title: title, initial: initial, keyboardType: keyboardType),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    this.keyboardType,
  });

  final String title;
  final String initial;
  final TextInputType? keyboardType;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('askTextField'),
        controller: _text,
        autofocus: true,
        keyboardType: widget.keyboardType,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('askTextOk'),
          onPressed: () => Navigator.pop(context, _text.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// Start time, then an optional end (cancel the second picker = no end).
/// Returns null when the first picker is dismissed.
Future<({int start, int? end})?> pickTimes(
  BuildContext context, {
  int? start,
  int? end,
}) async {
  final picked = await showSelaTimePicker(
    context: context,
    initialMinutes: start ?? 9 * 60,
    range: true,
    initialEnd: end,
  );
  return picked?.start == null
      ? null
      : (start: picked!.start!, end: picked.end);
}
