import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../core/services/app_config.dart';
import '../core/services/dio_service.dart';
import '../data/data_source/images_data_source.dart';
import '../data/data_source/images_data_source_impl.dart';
import '../data/data_source/images_local_data_source.dart';
import '../data/data_source/images_local_data_source_impl.dart';
import '../data/repository/images_repository_impl.dart';
import '../domain/repositories/images_repository.dart';
import '../domain/usecase/apod_images_usecase.dart';
import '../presentation/home/home_cubit.dart';

final getIt = GetIt.instance;

Future<void> init({AppConfig? config}) async {
  final appConfig = config ?? AppConfig.fromEnvironment();

  getIt.registerLazySingleton<Dio>(() => DioService(appConfig).setup());
  getIt.registerLazySingleton<ImagesDataSource>(
    () => ImagesDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<ImagesLocalDataSource>(
    ImagesLocalDataSourceImpl.new,
  );
  getIt.registerLazySingleton<ImagesRepository>(
    () => ImagesRepositoryImpl(remote: getIt(), local: getIt()),
  );
  getIt.registerLazySingleton<ApodImagesUsecase>(
    () => ApodImagesUsecase(getIt()),
  );
  getIt.registerFactory<HomeCubit>(() => HomeCubit(getIt()));
}
