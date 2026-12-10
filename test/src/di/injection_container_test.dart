import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/core/services/app_config.dart';
import 'package:nasa_apod/src/core/utils/exceptions.dart';
import 'package:nasa_apod/src/data/data_source/images_data_source.dart';
import 'package:nasa_apod/src/data/data_source/images_local_data_source.dart';
import 'package:nasa_apod/src/di/injection_container.dart';
import 'package:nasa_apod/src/domain/repositories/images_repository.dart';
import 'package:nasa_apod/src/domain/usecase/apod_images_usecase.dart';
import 'package:nasa_apod/src/presentation/home/home_cubit.dart';

void main() {
  const config = AppConfig(
    baseUrl: 'https://api.nasa.gov/',
    apiKey: 'test-key',
  );

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  test('init registers application dependencies', () async {
    await init(config: config);

    expect(getIt.isRegistered<Dio>(), isTrue);
    expect(getIt.isRegistered<ImagesDataSource>(), isTrue);
    expect(getIt.isRegistered<ImagesLocalDataSource>(), isTrue);
    expect(getIt.isRegistered<ImagesRepository>(), isTrue);
    expect(getIt.isRegistered<ApodImagesUsecase>(), isTrue);
    expect(getIt.isRegistered<HomeCubit>(), isTrue);

    expect(getIt<Dio>().options.baseUrl, config.baseUrl);
    expect(getIt<Dio>().options.queryParameters['api_key'], config.apiKey);
    expect(getIt<Dio>().options.receiveTimeout, const Duration(seconds: 30));
    expect(getIt<ImagesDataSource>(), isA<ImagesDataSource>());
    expect(getIt<ImagesLocalDataSource>(), isA<ImagesLocalDataSource>());
    expect(getIt<ImagesRepository>(), isA<ImagesRepository>());
    expect(getIt<ApodImagesUsecase>(), isA<ApodImagesUsecase>());
    expect(getIt<HomeCubit>(), isA<HomeCubit>());
  });

  test('init fails when api configuration is missing', () {
    expect(init(), throwsA(isA<ConfigurationException>()));
  });

  test('HomeCubit is registered as a factory', () async {
    await init(config: config);

    final first = getIt<HomeCubit>();
    final second = getIt<HomeCubit>();

    expect(identical(first, second), isFalse);

    await first.close();
    await second.close();
  });
}
