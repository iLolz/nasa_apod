import '../models/apod_image_model.dart';
import '../models/pagination_model.dart';

abstract class ImagesDataSource {
  const ImagesDataSource();

  Future<List<ApodImageModel>> getImages(PaginationModel pagination);
}
