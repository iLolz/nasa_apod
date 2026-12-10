import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/core/utils/formatters.dart';

void main() {
  group('Formatters.toYMD', () {
    test('pads month and day for the NASA date contract', () {
      expect(Formatters.toYMD(DateTime(2026, 9, 5)), '2026-09-05');
      expect(Formatters.toYMD(DateTime.utc(2026, 1, 9)), '2026-01-09');
    });
  });

  group('Formatters.toDateString', () {
    test('formats the stored calendar day', () {
      expect(Formatters.toDateString(DateTime.utc(2024, 1, 20)), '20/01/2024');
    });
  });
}
