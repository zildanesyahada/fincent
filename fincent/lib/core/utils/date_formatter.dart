import 'package:intl/intl.dart';

/// Formats dates for Fincent's en-US UI copy.
class DateFormatter {
  const DateFormatter._();

  static final DateFormat _headerDate = DateFormat('MMM d, yyyy', 'en_US');
  static final DateFormat _monthYear = DateFormat('MMM yyyy', 'en_US');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  /// Example: `Dec 20, 2026`.
  static String formatHeaderDate(DateTime date) => _headerDate.format(date);

  /// Example: `Dec 2026`.
  static String formatMonthYear(DateTime date) => _monthYear.format(date);

  /// Example: `2026-12-20` (for SQLite storage).
  static String formatIsoDate(DateTime date) => _isoDate.format(date);
}
