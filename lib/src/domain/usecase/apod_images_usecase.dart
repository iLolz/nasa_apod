import '../../core/utils/exceptions.dart';
import '../entities/apod_image.dart';
import '../entities/pagination.dart';
import '../repositories/images_repository.dart';

class ApodImagesUsecase {
  final ImagesRepository _repository;

  ApodImagesUsecase(this._repository);

  Future<List<ApodImage>> call(Pagination pagination) async {
    try {
      final images = await _repository.getImages(pagination);
      final newestFirst = [...images]
        ..sort((left, right) => right.date.compareTo(left.date));

      return newestFirst;
    } catch (error) {
      if (error is BaseException) {
        rethrow;
      }

      throw UsecaseException(error.toString());
    }
  }
}
