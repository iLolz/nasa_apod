import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/domain/entities/apod_calendar.dart';
import 'package:nasa_apod/src/domain/entities/pagination.dart';

void main() {
  group('ApodCalendar', () {
    test('uses the US Eastern civil date', () {
      expect(
        ApodCalendar.date(DateTime.utc(2026, 12, 11, 2)),
        DateTime(2026, 12, 10),
      );
      expect(
        ApodCalendar.date(DateTime.utc(2026, 7, 15, 3)),
        DateTime(2026, 7, 14),
      );
      expect(
        ApodCalendar.date(DateTime.utc(2026, 7, 15, 4)),
        DateTime(2026, 7, 15),
      );
      expect(
        ApodCalendar.date(DateTime.utc(2026, 3, 8, 4)),
        DateTime(2026, 3, 7),
      );
      expect(
        ApodCalendar.date(DateTime.utc(2026, 3, 8, 7)),
        DateTime(2026, 3, 8),
      );
    });
  });

  group('Pagination', () {
    test('empty creates a 10 day inclusive range ending on the APOD day', () {
      final pagination = Pagination.empty(now: DateTime.utc(2026, 12, 11, 2));

      expect(pagination.thumbs, isTrue);
      expect(pagination.endDate, DateTime(2026, 12, 10));
      expect(
        pagination.endDate.difference(pagination.startDate).inDays,
        Pagination.windowSize - 1,
      );
    });

    test('next shifts the window back by 10 days without overlap', () {
      final pagination = Pagination(
        startDate: DateTime(2024, 1, 11),
        endDate: DateTime(2024, 1, 21),
        thumbs: true,
      );

      final nextPage = pagination.next();

      expect(nextPage.startDate, DateTime(2024, 1, 1));
      expect(nextPage.endDate, DateTime(2024, 1, 10));
      expect(nextPage.thumbs, isTrue);
      expect(pagination.includes(nextPage.endDate), isFalse);
      expect(nextPage.includes(pagination.startDate), isFalse);
    });
  });
}
