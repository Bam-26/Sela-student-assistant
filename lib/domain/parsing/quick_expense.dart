import '../entities/expense.dart';
import 'money_parser.dart';
import 'text_scan.dart';

/// What a one-line "any other spending?" entry means.
typedef QuickExpense = ({
  int amountMinor,
  String currency,
  ExpenseCategory category,
  String? note,
});

/// Reads `kopi 8.5`, `RM12 grab`, `15rb makan`, `12`: the first amount
/// (explicit currency/multiplier first, else a plain number in
/// [currency]); the rest of the text becomes the note and picks the
/// category. Null when there is no amount.
QuickExpense? parseQuickExpense(String text, String currency) {
  final scan = TextScan(text);
  final money =
      parseExplicitMoney(scan, currency) ?? parseBareMoney(scan, currency);
  if (money == null) return null;
  final claimed = scan.spans.last;
  final note = (text.substring(0, claimed.start) + text.substring(claimed.end))
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return (
    amountMinor: money.amountMinor,
    currency: money.currency,
    category: categoryOf(text.toLowerCase()),
    note: note.isEmpty ? null : note,
  );
}
