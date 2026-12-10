import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/core/services/app_config.dart';
import 'package:nasa_apod/src/core/utils/exceptions.dart';
import 'package:nasa_apod/src/data/data_source/images_data_source.dart';
import 'package:nasa_apod/src/data/data_source/images_local_data_source.dart';
import 'package:nasa_apod/src/di/app_scope.dart';
import 'package:nasa_apod/src/domain/repositories/images_repository.dart';
import 'package:nasa_apod/src/domain/usecase/apod_images_usecase.dart';

void main() {
  const config = AppConfig(
    baseUrl: 'https://api.nasa.gov/',
    apiKey: 'test-key',
  );

  test('create wires the application dependencies', () {
    final scope = AppScope.create(config: config);

    expect(scope.dio.options.baseUrl, config.baseUrl);
    expect(scope.dio.options.queryParameters['api_key'], config.apiKey);
    expect(scope.dio.options.receiveTimeout, const Duration(seconds: 30));
    expect(scope.remote, isA<ImagesDataSource>());
    expect(scope.local, isA<ImagesLocalDataSource>());
    expect(scope.repository, isA<ImagesRepository>());
    expect(scope.usecase, isA<ApodImagesUsecase>());
  });

  test('create fails when api configuration is missing', () {
    expect(AppScope.create, throwsA(isA<ConfigurationException>()));
  });
}
