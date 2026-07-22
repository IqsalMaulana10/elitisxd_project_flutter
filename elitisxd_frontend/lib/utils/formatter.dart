import 'package:intl/intl.dart';

/// Utility class for formatting dates, numbers, and currency values.
class AppFormatter {
  /// Format database date string to user friendly readable string (e.g. 11 Juli 2026).
  static String formatDate(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd MMMM yyyy').format(dateTime);
    } catch (_) {
      return dateStr;
    }
  }

  /// Format rating score (e.g. 8.1234 -> 8.1).
  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }
}
