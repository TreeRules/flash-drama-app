class DateUtil {
  DateUtil._();

  static String format(DateTime? value, {String fallback = ''}) {
    if (value == null) {
      return fallback;
    }
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static String formatMinute(DateTime? value, {String fallback = ''}) {
    if (value == null) {
      return fallback;
    }
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${format(value)} $hour:$minute';
  }
}
