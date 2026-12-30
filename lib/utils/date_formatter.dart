import 'package:intl/intl.dart';

/// Formatting helpers for message timestamps and day divider labels.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _fullDateFormat = DateFormat('EEEE, MMMM d');
  static final DateFormat _fullDateWithYearFormat = DateFormat(
    'EEEE, MMMM d, y',
  );

  /// Formats a message timestamp like `10:42 AM`.
  static String formatTime(DateTime timestamp) {
    return _timeFormat.format(timestamp);
  }

  /// Returns `true` when two dates share the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns a Slack-style day divider label (`Today`, `Yesterday`, or date).
  static String formatDayDivider(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (date.year == current.year) {
      return _fullDateFormat.format(date);
    }
    return _fullDateWithYearFormat.format(date);
  }
}
