import 'package:intl/intl.dart';

/// Formats integer Indonesian Rupiah (IDR) amounts using id-ID conventions.
class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _decimalFormat = NumberFormat.decimalPattern(
    'id_ID',
  );

  /// Formats an integer amount as `Rp 18.750.000` (never appends `,00`).
  static String formatIdr(int amount, {bool showSign = false}) {
    final absFormatted = _decimalFormat.format(amount.abs());
    if (amount < 0) return '-Rp $absFormatted';
    if (showSign && amount > 0) return '+Rp $absFormatted';
    return 'Rp $absFormatted';
  }

  /// Formats an integer amount compactly for charts & tight cells.
  /// Examples: `8300000` -> `Rp 8.3M`, `125000` -> `125K`, `500` -> `Rp 500`.
  static String formatCompactIdr(int amount) {
    final sign = amount < 0 ? '-' : '';
    final abs = amount.abs();
    if (abs >= 1000000) {
      final millions = abs / 1000000;
      final label = millions == millions.roundToDouble()
          ? millions.toInt().toString()
          : millions.toStringAsFixed(1);
      return '${sign}Rp ${label}M';
    }
    if (abs >= 1000) {
      final thousands = (abs / 1000).round();
      return '$sign${thousands}K';
    }
    return '${sign}Rp $abs';
  }
}
