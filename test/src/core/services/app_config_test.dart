import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/core/services/app_config.dart';
import 'package:nasa_apod/src/core/utils/exceptions.dart';

void main() {
  test('fromEnvironment rejects empty dart-define values', () {
    expect(AppConfig.fromEnvironment, throwsA(isA<ConfigurationException>()));
  });
}
