import '../entities/apod_image.dart';
import '../entities/pagination.dart';

abstract class ImagesRepository {
  const ImagesRepository();

  Future<List<ApodImage>> getImages(Pagination pagination);
}
