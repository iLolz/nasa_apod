import 'dart:developer';

import '../../core/utils/exceptions.dart';
import '../../domain/entities/apod_calendar.dart';
import '../../domain/entities/apod_image.dart';
import '../../domain/entities/pagination.dart';
import '../../domain/repositories/images_repository.dart';
import '../data_source/images_data_source.dart';
import '../data_source/images_local_data_source.dart';
import '../models/apod_image_model.dart';
import '../models/pagination_model.dart';

class ImagesRepositoryImpl extends ImagesRepository {
  final ImagesDataSource _dataSource;
  final ImagesLocalDataSource _localDataSource;
  final DateTime Function() _clock;

  ImagesRepositoryImpl({
    required ImagesDataSource remote,
    required ImagesLocalDataSource local,
    DateTime Function()? clock,
  }) : _dataSource = remote,
       _localDataSource = local,
       _clock = clock ?? DateTime.now;

  @override
  Future<List<ApodImage>> getImages(Pagination pagination) async {
    try {
      final paginationModel = PaginationModel.fromPagination(pagination);
      final cached = await _readCache(pagination, paginationModel);

      if (cached != null) {
        return _toEntities(cached);
      }

      final response = await _dataSource.getImages(paginationModel);
      await _saveCache(paginationModel, response);

      return _toEntities(response);
    } catch (error) {
      if (error is BaseException) {
        rethrow;
      }

      throw RepositoryException(error.toString());
    }
  }

  Future<List<ApodImageModel>?> _readCache(
    Pagination pagination,
    PaginationModel paginationModel,
  ) async {
    if (pagination.includes(ApodCalendar.date(_clock()))) {
      return null;
    }

    try {
      final cached = await _localDataSource.getImages(paginationModel);

      if (cached == null || cached.isEmpty) {
        return null;
      }

      return cached;
    } catch (error, stackTrace) {
      log(
        'Local APOD cache read failed',
        name: 'ImagesRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  Future<void> _saveCache(
    PaginationModel pagination,
    List<ApodImageModel> images,
  ) async {
    try {
      await _localDataSource.saveImages(pagination, images);
    } catch (error, stackTrace) {
      log(
        'Local APOD cache write failed',
        name: 'ImagesRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  List<ApodImage> _toEntities(List<ApodImageModel> response) {
    return [for (final item in response) item.toEntity()];
  }
}
