import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/utils/exceptions.dart';
import '../models/apod_image_model.dart';
import '../models/pagination_model.dart';
import 'images_cache_key.dart';
import 'images_local_data_source.dart';

typedef DirectoryProvider = Future<Directory> Function();

class ImagesLocalDataSourceImpl extends ImagesLocalDataSource {
  const ImagesLocalDataSourceImpl({
    this.directoryProvider = getApplicationSupportDirectory,
  });

  final DirectoryProvider directoryProvider;

  @override
  Future<List<ApodImageModel>?> getImages(PaginationModel pagination) async {
    try {
      final file = await _cacheFile(pagination);

      if (!file.existsSync()) {
        return null;
      }

      final decoded = jsonDecode(await file.readAsString());

      if (decoded is! List) {
        throw DataSourceException('Cache payload is not a list');
      }

      return _parseItems(decoded);
    } catch (error) {
      if (error is BaseException) {
        rethrow;
      }

      throw DataSourceException(error.toString());
    }
  }

  @override
  Future<void> saveImages(
    PaginationModel pagination,
    List<ApodImageModel> images,
  ) async {
    try {
      final file = await _cacheFile(pagination);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode(
          images.map((image) => image.toMap()).toList(growable: false),
        ),
      );
    } catch (error) {
      if (error is BaseException) {
        rethrow;
      }

      throw DataSourceException(error.toString());
    }
  }

  List<ApodImageModel> _parseItems(List<dynamic> decoded) {
    final images = <ApodImageModel>[];

    for (final item in decoded) {
      try {
        images.add(
          ApodImageModel.fromMap(Map<String, dynamic>.from(item as Map)),
        );
      } catch (error) {
        log(
          'Skipped invalid cached APOD item',
          name: 'ImagesLocalDataSourceImpl',
          error: error,
        );
      }
    }

    return images;
  }

  Future<File> _cacheFile(PaginationModel pagination) async {
    final directory = await directoryProvider();
    final cacheDirectory = Directory('${directory.path}/apod_cache');

    return File('${cacheDirectory.path}/${imagesCacheKey(pagination)}');
  }
}
