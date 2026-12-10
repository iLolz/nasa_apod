import 'package:intl/intl.dart';

class Formatters {
  static final DateFormat _yearMonthDay = DateFormat('yyyy-MM-dd');
  static final DateFormat _dayMonthYear = DateFormat('dd/MM/yyyy');

  static String toYMD(DateTime date) {
    return _yearMonthDay.format(_calendarDate(date));
  }

  static String toDateString(DateTime date) {
    return _dayMonthYear.format(_calendarDate(date));
  }

  /// Keeps the year, month and day stored on [date] instead of shifting them
  /// into the device time zone.
  static DateTime _calendarDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
