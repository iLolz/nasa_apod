/// Civil date used by NASA APOD, which rolls over at midnight in
/// America/New_York.
class ApodCalendar {
  const ApodCalendar._();

  static DateTime date(DateTime moment) {
    final utc = moment.toUtc();
    final eastern = utc.add(_easternOffset(utc));

    return DateTime(eastern.year, eastern.month, eastern.day);
  }

  static Duration _easternOffset(DateTime utc) {
    if (_isEasternDaylightTime(utc)) {
      return const Duration(hours: -4);
    }

    return const Duration(hours: -5);
  }

  /// US Eastern daylight time runs from 07:00 UTC on the second Sunday of
  /// March until 06:00 UTC on the first Sunday of November.
  static bool _isEasternDaylightTime(DateTime utc) {
    final start = _dstStartUtc(utc.year);
    final end = _dstEndUtc(utc.year);

    return !utc.isBefore(start) && utc.isBefore(end);
  }

  static DateTime _dstStartUtc(int year) {
    return DateTime.utc(
      year,
      DateTime.march,
      _nthSunday(year, DateTime.march, 2),
      7,
    );
  }

  static DateTime _dstEndUtc(int year) {
    return DateTime.utc(
      year,
      DateTime.november,
      _nthSunday(year, DateTime.november, 1),
      6,
    );
  }

  static int _nthSunday(int year, int month, int occurrence) {
    final firstDay = DateTime.utc(year, month);
    final daysUntilSunday = (DateTime.sunday - firstDay.weekday + 7) % 7;

    return 1 + daysUntilSunday + (occurrence - 1) * 7;
  }
}
