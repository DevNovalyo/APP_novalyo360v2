import 'package:intl/intl.dart';

class DateHelper {
  /// Formats a [DateTime] to a French string (e.g., 20/05/2024)
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  /// Formats a [DateTime] to a French string with 24h time (e.g., 20/05/2024 14:30)
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(date);
  }

  /// Parses an ISO string and formats it to French
  static String formatIsoString(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final date = DateTime.parse(isoString);
      return formatDate(date);
    } catch (e) {
      return isoString; // Return original if parsing fails
    }
  }

  /// Parses an ISO string and formats it to French with time
  static String formatIsoStringWithTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final date = DateTime.parse(isoString);
      return formatDateTime(date);
    } catch (e) {
      return isoString;
    }
  }
}
