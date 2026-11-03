import '../entities/expense.dart';
import 'parse_result.dart';
import 'text_scan.dart';
import 'vocab.dart';

/// Decimal places of a currency's minor unit. Rupiah (and a few others)
/// are logged in whole units, so `15rb` IDR = 15000.
int currencyDecimals(String currency) => switch (currency.toUpperCase()) {
  'IDR' || 'JPY' || 'KRW' || 'VND' || 'CLP' || 'ISK' || 'UGX' => 0,
  _ => 2,
};

/// `MYR 12.00`, `IDR 15000`.
String formatMoney(int amountMinor, String currency) {
  final decimals = currencyDecimals(currency);
  var scale = 1;
  for (var i = 0; i < decimals; i++) {
    scale *= 10;
  }
  return '$currency ${(amountMinor / scale).toStringAsFixed(decimals)}';
}

/// An amount found in the text.
typedef Money = ({int amountMinor, String currency});

const _num = r'(\d+(?:[.,]\d+)*)';
const _multipliers = {
  'rb': 1000,
  'ribu': 1000,
  'k': 1000,
  'jt': 1000000,
  'juta': 1000000,
};
final _mult = '(${alt(_multipliers.keys)})';
const _codes = {
  'rm': 'MYR',
  'myr': 'MYR',
  'ringgit': 'MYR',
  'rp': 'IDR',
  'idr': 'IDR',
  'rupiah': 'IDR',
  'usd': 'USD',
  r'$': 'USD',
  'sgd': 'SGD',
  r's$': 'SGD',
  'eur': 'EUR',
  '€': 'EUR',
};
final _prefixCodes = alt([
  'rm',
  'rp',
  'idr',
  'myr',
  'usd',
  r'$',
  'sgd',
  r's$',
  '€',
]);
final _suffixCodes = alt([
  'rm',
  'rp',
  'myr',
  'ringgit',
  'idr',
  'rupiah',
  'usd',
  'sgd',
  'eur',
]);

/// Amounts with an explicit currency or multiplier: `RM15`, `Rp15.000`,
/// `15rb`, `15 ribu`, `15k`, `12 ringgit`, `1000rm`.
Money? parseExplicitMoney(TextScan scan, String defaultCurrency) {
  final prefixed = scan.firstFree(
    rx('(?<![\\p{L}\\p{N}])($_prefixCodes)\\.?\\s?$_num(?:\\s?$_mult)?$we'),
  );
  if (prefixed != null) {
    final code = _codes[prefixed.group(1)!.toLowerCase()]!;
    return _claim(scan, prefixed, prefixed.group(2)!, prefixed.group(3), code);
  }
  final suffixed = scan.firstFree(
    rx('$wb$_num\\s?(?:$_mult\\s?)?($_suffixCodes)$we'),
  );
  if (suffixed != null) {
    final code = _codes[suffixed.group(3)!.toLowerCase()]!;
    return _claim(scan, suffixed, suffixed.group(1)!, suffixed.group(2), code);
  }
  final multiplied = scan.firstFree(rx('$wb$_num\\s?$_mult$we'));
  if (multiplied != null) {
    return _claim(
      scan,
      multiplied,
      multiplied.group(1)!,
      multiplied.group(2),
      defaultCurrency,
    );
  }
  return null;
}

/// A plain number (`8.5`, `4,50`, `15`) read as money in [currency].
/// Only called when the text has a spend cue or starts with the number.
Money? parseBareMoney(
  TextScan scan,
  String currency, {
  bool leadingOnly = false,
}) {
  final pattern = rx('(?<![\\p{L}\\p{N}:/\\-#])$_num(?![\\p{L}\\p{N}:/%\\-#])');
  for (final m in scan.free(pattern)) {
    if (leadingOnly && scan.text.substring(0, m.start).trim().isNotEmpty) {
      return null;
    }
    final money = _claim(scan, m, m.group(1)!, null, currency);
    if (money != null) return money;
  }
  return null;
}

Money? _claim(
  TextScan scan,
  RegExpMatch m,
  String number,
  String? multiplier,
  String currency,
) {
  final value = parseAmount(number);
  if (value == null) return null;
  final mult = multiplier == null ? 1 : _multipliers[multiplier.toLowerCase()]!;
  var scale = 1;
  for (var i = 0; i < currencyDecimals(currency); i++) {
    scale *= 10;
  }
  final minor = (value * mult * scale).round();
  if (minor <= 0) return null;
  scan.claim(m.start, m.end, SpanKind.money);
  return (amountMinor: minor, currency: currency);
}

/// Reads `15.000` / `1,250` (thousands) and `8.5` / `4,50` (decimals):
/// a final group of exactly 3 digits is a thousands group.
double? parseAmount(String text) {
  final groups = text.split(RegExp('[.,]'));
  if (groups.any((g) => g.isEmpty)) return null;
  if (groups.length == 1) return double.parse(text);
  final last = groups.last;
  if (last.length == 3) return double.parse(groups.join());
  final whole = groups.sublist(0, groups.length - 1).join();
  return double.parse('$whole.$last');
}

/// Category from keywords in [text]; [ExpenseCategory.other] when none.
ExpenseCategory categoryOf(String text) {
  for (final entry in categoryWords.entries) {
    if (rx('$wb(${alt(entry.value)})$we').hasMatch(text)) return entry.key;
  }
  return ExpenseCategory.other;
}

/// Whether [text] contains any spend cue (category or generic word).
bool hasSpendCue(String text) => rx(
  '$wb(${alt([...genericSpendWords, ...categoryWords.values.expand((w) => w)])})$we',
).hasMatch(text);
