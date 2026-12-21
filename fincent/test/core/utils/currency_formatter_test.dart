import 'package:fincent/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter.formatIdr', () {
    test('formats positive integer without decimals', () {
      expect(CurrencyFormatter.formatIdr(18750000), 'Rp 18.750.000');
    });

    test('formats zero cleanly', () {
      expect(CurrencyFormatter.formatIdr(0), 'Rp 0');
    });

    test('formats negative integer with leading minus', () {
      expect(CurrencyFormatter.formatIdr(-125000), '-Rp 125.000');
    });

    test('formats signed positive integer when showSign is true', () {
      expect(
        CurrencyFormatter.formatIdr(7000000, showSign: true),
        '+Rp 7.000.000',
      );
    });
  });

  group('CurrencyFormatter.formatCompactIdr', () {
    test('formats millions cleanly', () {
      expect(CurrencyFormatter.formatCompactIdr(8300000), 'Rp 8.3M');
      expect(CurrencyFormatter.formatCompactIdr(5000000), 'Rp 5M');
    });

    test('formats thousands cleanly', () {
      expect(CurrencyFormatter.formatCompactIdr(125000), '125K');
    });

    test('formats small amounts under 1000', () {
      expect(CurrencyFormatter.formatCompactIdr(500), 'Rp 500');
    });
  });
}
