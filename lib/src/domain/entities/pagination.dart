import 'package:equatable/equatable.dart';

import 'apod_calendar.dart';

class Pagination extends Equatable {
  static const windowSize = 10;

  final DateTime startDate;
  final DateTime endDate;
  final bool thumbs;

  const Pagination({
    required this.startDate,
    required this.endDate,
    required this.thumbs,
  });

  factory Pagination.empty({DateTime? now}) {
    final endDate = ApodCalendar.date(now ?? DateTime.now());

    return Pagination(
      startDate: endDate.subtract(const Duration(days: windowSize - 1)),
      endDate: endDate,
      thumbs: true,
    );
  }

  Pagination next() {
    return Pagination(
      startDate: startDate.subtract(const Duration(days: windowSize)),
      endDate: startDate.subtract(const Duration(days: 1)),
      thumbs: thumbs,
    );
  }

  bool includes(DateTime day) {
    final start = _dateOnly(startDate);
    final end = _dateOnly(endDate);
    final target = _dateOnly(day);

    return !target.isBefore(start) && !target.isAfter(end);
  }

  static DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  @override
  List<Object?> get props => [startDate, endDate, thumbs];
}
