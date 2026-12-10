import 'package:dio/dio.dart';

import '../core/services/app_config.dart';
import '../core/services/dio_service.dart';
import '../data/data_source/images_data_source.dart';
import '../data/data_source/images_data_source_impl.dart';
import '../data/data_source/images_local_data_source.dart';
import '../data/data_source/images_local_data_source_impl.dart';
import '../data/repository/images_repository_impl.dart';
import '../domain/repositories/images_repository.dart';
import '../domain/usecase/apod_images_usecase.dart';

class AppScope {
  AppScope({
    required this.dio,
    required this.remote,
    required this.local,
    required this.repository,
    required this.usecase,
  });

  factory AppScope.create({AppConfig? config}) {
    final appConfig = config ?? AppConfig.fromEnvironment();
    final dio = DioService(appConfig).setup();
    final remote = ImagesDataSourceImpl(dio);
    final local = ImagesLocalDataSourceImpl();
    final repository = ImagesRepositoryImpl(remote: remote, local: local);

    return AppScope(
      dio: dio,
      remote: remote,
      local: local,
      repository: repository,
      usecase: ApodImagesUsecase(repository),
    );
  }

  final Dio dio;
  final ImagesDataSource remote;
  final ImagesLocalDataSource local;
  final ImagesRepository repository;
  final ApodImagesUsecase usecase;
}
