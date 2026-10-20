import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/format.dart';

void main() {
  test('formatCurrency uses intl symbols and currency decimals', () {
    expect(formatCurrency('en', 1250, 'MYR'), 'RM12.50');
    expect(formatCurrency('en', 123456, 'myr'), 'RM1,234.56');
    expect(formatCurrency('id', 15000, 'IDR'), 'Rp15.000');
    expect(formatCurrency('en', 999, 'USD'), r'$9.99');
    expect(formatCurrency('en', 500, 'BTC'), contains('5.00'));
  });
}
