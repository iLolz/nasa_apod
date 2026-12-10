import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/core/utils/exceptions.dart';
import 'package:nasa_apod/src/data/data_source/images_data_source.dart';
import 'package:nasa_apod/src/data/data_source/images_local_data_source.dart';
import 'package:nasa_apod/src/data/models/apod_image_model.dart';
import 'package:nasa_apod/src/data/models/pagination_model.dart';
import 'package:nasa_apod/src/data/repository/images_repository_impl.dart';
import 'package:nasa_apod/src/domain/entities/pagination.dart';

void main() {
  group('ImagesRepositoryImpl', () {
    test('keeps source order for the use case to sort', () async {
      final dataSource = _FakeImagesDataSource(
        result: [
          _model(title: 'Older', date: '2024-01-19'),
          _model(title: 'Newer', date: '2024-01-20'),
        ],
      );
      final localDataSource = _FakeImagesLocalDataSource();
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: localDataSource,
      );
      final pagination = Pagination(
        startDate: DateTime(2024, 1, 10),
        endDate: DateTime(2024, 1, 20),
        thumbs: true,
      );

      final images = await repository.getImages(pagination);

      expect(dataSource.receivedPagination?.startDate, pagination.startDate);
      expect(dataSource.receivedPagination?.endDate, pagination.endDate);
      expect(localDataSource.savedImages, hasLength(2));
      expect(images.map((image) => image.title), ['Older', 'Newer']);
    });

    test('returns cached images before remote fetch', () async {
      final dataSource = _FakeImagesDataSource(
        result: [_model(title: 'Remote')],
      );
      final localDataSource = _FakeImagesLocalDataSource(
        result: [_model(title: 'Cached')],
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: localDataSource,
      );

      final images = await repository.getImages(_pagination());

      expect(images.single.title, 'Cached');
      expect(dataSource.receivedPagination, isNull);
    });

    test('treats an empty cache as a miss', () async {
      final dataSource = _FakeImagesDataSource(
        result: [_model(title: 'Remote')],
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(result: const []),
      );

      final images = await repository.getImages(_pagination());

      expect(images.single.title, 'Remote');
      expect(dataSource.receivedPagination, isNotNull);
    });

    test('falls back to the network when the cache cannot be read', () async {
      final dataSource = _FakeImagesDataSource(
        result: [_model(title: 'Remote')],
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(
          getError: DataSourceException('corrupt'),
        ),
      );

      final images = await repository.getImages(_pagination());

      expect(images.single.title, 'Remote');
    });

    test('returns remote images when saving the cache fails', () async {
      final dataSource = _FakeImagesDataSource(
        result: [_model(title: 'Remote')],
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(
          saveError: DataSourceException('disk full'),
        ),
      );

      final images = await repository.getImages(_pagination());

      expect(images.single.title, 'Remote');
    });

    test('bypasses cache for the window that includes the APOD day', () async {
      final dataSource = _FakeImagesDataSource(
        result: [_model(title: 'Fresh')],
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(result: [_model(title: 'Stale')]),
        clock: () => DateTime.utc(2024, 6, 15, 16),
      );

      final images = await repository.getImages(
        Pagination(
          startDate: DateTime(2024, 6, 10),
          endDate: DateTime(2024, 6, 15),
          thumbs: true,
        ),
      );

      expect(images.single.title, 'Fresh');
      expect(dataSource.receivedPagination, isNotNull);
    });

    test('rethrows known base exceptions', () async {
      final dataSource = _FakeImagesDataSource(
        error: DataSourceException('broken'),
      );
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(),
      );

      expect(
        () => repository.getImages(_pagination()),
        throwsA(isA<DataSourceException>()),
      );
    });

    test('wraps unknown exceptions with RepositoryException', () async {
      final dataSource = _FakeImagesDataSource(error: Exception('broken'));
      final repository = ImagesRepositoryImpl(
        remote: dataSource,
        local: _FakeImagesLocalDataSource(),
      );

      expect(
        () => repository.getImages(_pagination()),
        throwsA(isA<RepositoryException>()),
      );
    });
  });
}

Pagination _pagination() {
  return Pagination(
    startDate: DateTime(2024, 1, 10),
    endDate: DateTime(2024, 1, 20),
    thumbs: true,
  );
}

ApodImageModel _model({required String title, String date = '2024-01-20'}) {
  return ApodImageModel.fromMap({
    'date': date,
    'explanation': title,
    'url': 'https://example.com/$title.jpg',
    'title': title,
    'media_type': 'image',
  });
}

class _FakeImagesDataSource implements ImagesDataSource {
  _FakeImagesDataSource({this.result = const [], this.error});

  final List<ApodImageModel> result;
  final Object? error;
  PaginationModel? receivedPagination;

  @override
  Future<List<ApodImageModel>> getImages(PaginationModel pagination) async {
    receivedPagination = pagination;

    if (error != null) {
      throw error!;
    }

    return result;
  }
}

class _FakeImagesLocalDataSource implements ImagesLocalDataSource {
  _FakeImagesLocalDataSource({this.result, this.getError, this.saveError});

  final List<ApodImageModel>? result;
  final Object? getError;
  final Object? saveError;
  List<ApodImageModel> savedImages = <ApodImageModel>[];

  @override
  Future<List<ApodImageModel>?> getImages(PaginationModel pagination) async {
    if (getError != null) {
      throw getError!;
    }

    return result;
  }

  @override
  Future<void> saveImages(
    PaginationModel pagination,
    List<ApodImageModel> images,
  ) async {
    if (saveError != null) {
      throw saveError!;
    }

    savedImages = images;
  }
}
