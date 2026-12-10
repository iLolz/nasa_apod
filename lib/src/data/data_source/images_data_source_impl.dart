import 'dart:developer';
import 'dart:isolate';

import 'package:dio/dio.dart';

import '../../core/utils/exceptions.dart';
import '../models/apod_image_model.dart';
import '../models/pagination_model.dart';
import 'images_data_source.dart';

class ImagesDataSourceImpl extends ImagesDataSource {
  final Dio _client;
  final Duration retryDelay;

  const ImagesDataSourceImpl(
    this._client, {
    this.retryDelay = const Duration(milliseconds: 400),
  });

  @override
  Future<List<ApodImageModel>> getImages(PaginationModel pagination) {
    return _getImages(pagination, allowRetry: true);
  }

  Future<List<ApodImageModel>> _getImages(
    PaginationModel pagination, {
    required bool allowRetry,
  }) async {
    try {
      final response = await _client.get<dynamic>(
        '/planetary/apod',
        queryParameters: pagination.toMap(),
      );
      final payload = (response.data as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(growable: false);
      final result = await Isolate.run(() => _parseApodImages(payload));

      for (final skippedItem in result.skippedItems) {
        log(
          skippedItem.date == null
              ? 'Error while parsing image'
              : 'Image with date ${skippedItem.date} is not available',
          name: 'ImagesDataSourceImpl',
          error: skippedItem.error,
        );
      }

      return result.data;
    } on DioException catch (error, stackTrace) {
      if (allowRetry && _shouldRetry(error)) {
        await Future<void>.delayed(retryDelay);

        return _getImages(pagination, allowRetry: false);
      }

      log(
        'APOD request failed',
        name: 'ImagesDataSourceImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw _mapDioException(error);
    } catch (error, stackTrace) {
      log(
        'APOD request failed',
        name: 'ImagesDataSourceImpl',
        error: error,
        stackTrace: stackTrace,
      );
      if (error is BaseException) {
        rethrow;
      }

      throw DataSourceException(error.toString());
    }
  }

  bool _shouldRetry(DioException error) {
    final statusCode = error.response?.statusCode;

    return statusCode == 429 ||
        (statusCode != null && statusCode >= 500 && statusCode < 600);
  }

  Exception _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final isTransportError =
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError;
    final isRemoteFailure =
        statusCode == 403 ||
        statusCode == 429 ||
        (statusCode != null && statusCode >= 500);

    if (isTransportError || isRemoteFailure) {
      return NetworkException(error.message ?? error.toString());
    }

    return DataSourceException(error.message ?? error.toString());
  }
}

_ParseResult _parseApodImages(List<Map<String, dynamic>> payload) {
  final data = <ApodImageModel>[];
  final skippedItems = <_SkippedItem>[];

  for (final item in payload) {
    try {
      data.add(ApodImageModel.fromMap(item));
    } catch (error) {
      skippedItems.add(
        _SkippedItem(date: item['date']?.toString(), error: error.toString()),
      );
    }
  }

  return _ParseResult(data: data, skippedItems: skippedItems);
}

class _ParseResult {
  const _ParseResult({required this.data, required this.skippedItems});

  final List<ApodImageModel> data;
  final List<_SkippedItem> skippedItems;
}

class _SkippedItem {
  const _SkippedItem({required this.date, required this.error});

  final String? date;
  final String error;
}
