import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/data/data_source/images_local_data_source_memory.dart';
import 'package:nasa_apod/src/data/models/apod_image_model.dart';
import 'package:nasa_apod/src/data/models/pagination_model.dart';

void main() {
  test('memory cache stores images for the same pagination window', () async {
    final dataSource = ImagesLocalDataSourceImpl();
    final pagination = PaginationModel(
      startDate: DateTime(2024, 1, 10),
      endDate: DateTime(2024, 1, 20),
      thumbs: true,
    );
    final model = ApodImageModel.fromMap({
      'date': '2024-01-20',
      'explanation': 'A nebula.',
      'url': 'https://example.com/image.jpg',
      'title': 'Nebula',
      'media_type': 'image',
    });

    expect(await dataSource.getImages(pagination), isNull);

    await dataSource.saveImages(pagination, [model]);

    final restored = await dataSource.getImages(pagination);

    expect(restored, isNotNull);
    expect(restored!.single.title, 'Nebula');
  });
}
