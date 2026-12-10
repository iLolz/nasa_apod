import '../models/apod_image_model.dart';
import '../models/pagination_model.dart';
import 'images_cache_key.dart';
import 'images_local_data_source.dart';

class ImagesLocalDataSourceImpl extends ImagesLocalDataSource {
  ImagesLocalDataSourceImpl({Map<String, List<ApodImageModel>>? store})
    : _store = store ?? <String, List<ApodImageModel>>{};

  final Map<String, List<ApodImageModel>> _store;

  @override
  Future<List<ApodImageModel>?> getImages(PaginationModel pagination) async {
    final cached = _store[imagesCacheKey(pagination)];

    if (cached == null) {
      return null;
    }

    return List<ApodImageModel>.from(cached);
  }

  @override
  Future<void> saveImages(
    PaginationModel pagination,
    List<ApodImageModel> images,
  ) async {
    _store[imagesCacheKey(pagination)] = List<ApodImageModel>.from(images);
  }
}
