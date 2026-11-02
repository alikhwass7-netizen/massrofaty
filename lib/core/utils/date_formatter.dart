import 'package:intl/intl.dart';

class DateFormatter {
  static const List<String> arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];

  static String formatFull(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(date.year, date.month, date.day);

    if (itemDate == today) {
      return 'اليوم، ${DateFormat('hh:mm a').format(date)}';
    } else if (itemDate == today.subtract(const Duration(days: 1))) {
      return 'أمس، ${DateFormat('hh:mm a').format(date)}';
    }

    final monthName = arabicMonths[date.month - 1];
    return '${date.day} $monthName ${date.year}';
  }

  static String formatShort(DateTime date) {
    final monthName = arabicMonths[date.month - 1];
    return '${date.day} $monthName';
  }

  static String formatMonthYear(int month, int year) {
    final monthName = arabicMonths[month - 1];
    return '$monthName $year';
  }
}

