import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats digit-only input with Indonesian dot thousand separators
/// (e.g. `1500000` -> `1.500.000`) while keeping cursor position natural.
///
/// Designed to pair with [FilteringTextInputFormatter.digitsOnly] and a
/// static `Rp` prefix rendered outside the [TextEditingController].
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  ThousandsSeparatorInputFormatter();

  static final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  /// Parses a formatted numeric string (e.g. `1.500.000`) into an `int`.
  /// Returns `0` when the string is empty or contains no valid digits.
  static int parseToInt(String formattedText) {
    final digits = formattedText.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  /// Formats an integer as dot-separated digits without any `Rp` prefix.
  static String formatDigits(int amount) {
    if (amount <= 0) return '';
    return _formatter.format(amount);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawDigits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (rawDigits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Strip leading zeros except when the entire input is "0".
    final normalized = rawDigits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final parsed = int.tryParse(normalized);
    if (parsed == null) return oldValue;

    final formatted = _formatter.format(parsed);

    // Count how many digits sit to the left of the user's cursor in newValue.
    final rawCursor = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final digitsBeforeCursor = newValue.text
        .substring(0, rawCursor)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    final offset = _cursorOffsetForDigitCount(formatted, digitsBeforeCursor);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  int _cursorOffsetForDigitCount(String formatted, int targetDigits) {
    if (targetDigits <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seen++;
        if (seen == targetDigits) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
}
