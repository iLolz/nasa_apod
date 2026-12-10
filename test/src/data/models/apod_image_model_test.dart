import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/data/models/apod_image_model.dart';
import 'package:nasa_apod/src/domain/entities/apod_image.dart';

void main() {
  group('ApodImageModel.fromMap', () {
    test('parses image payload using hdurl when available', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A nebula.',
        'hdurl': 'https://example.com/hd.jpg',
        'url': 'https://example.com/image.jpg',
        'title': 'Nebula',
        'media_type': 'image',
        'copyright': 'NASA / ESA',
      });

      expect(model.date, DateTime.parse('2024-01-20'));
      expect(model.explanation, 'A nebula.');
      expect(model.hdImageUrl, 'https://example.com/hd.jpg');
      expect(model.imageUrl, 'https://example.com/image.jpg');
      expect(model.mediaType, 'image');
      expect(model.copyright, 'NASA / ESA');
      expect(model.toEntity().copyright, 'NASA / ESA');
      expect(model.toEntity().mediaType, ApodMediaType.image);
    });

    test('falls back to url when hdurl is missing', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A nebula.',
        'url': 'https://example.com/image.jpg',
        'title': 'Nebula',
        'media_type': 'image',
      });

      expect(model.hdImageUrl, 'https://example.com/image.jpg');
      expect(model.imageUrl, 'https://example.com/image.jpg');
      expect(model.copyright, isNull);
    });

    test('uses thumbnail for video preview and video url as hd source', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A space video.',
        'url': 'https://youtube.com/watch?v=abc123',
        'thumbnail_url': 'https://example.com/thumb.jpg',
        'title': 'Launch',
        'media_type': 'video',
      });

      expect(model.hdImageUrl, 'https://youtube.com/watch?v=abc123');
      expect(model.imageUrl, 'https://example.com/thumb.jpg');
      expect(model.mediaType, 'video');
      expect(model.toEntity().mediaType, ApodMediaType.video);
    });

    test('uses empty preview url when video thumbnail is missing', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A space video.',
        'url': 'https://youtube.com/watch?v=abc123',
        'title': 'Launch',
        'media_type': 'video',
      });

      expect(model.hdImageUrl, 'https://youtube.com/watch?v=abc123');
      expect(model.imageUrl, isEmpty);
    });

    test('maps unknown media types without treating them as images', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'Other media.',
        'url': 'https://example.com/file',
        'title': 'Other',
        'media_type': 'other',
      });

      expect(model.toEntity().mediaType, ApodMediaType.unknown);
    });
  });

  group('ApodImageModel.toMap', () {
    test('round trips a video without swapping the youtube url', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A space video.',
        'url': 'https://youtube.com/watch?v=abc123',
        'thumbnail_url': 'https://example.com/thumb.jpg',
        'title': 'Launch',
        'media_type': 'video',
        'copyright': 'NASA',
      });

      final restored = ApodImageModel.fromMap(model.toMap());

      expect(restored.hdImageUrl, model.hdImageUrl);
      expect(restored.imageUrl, model.imageUrl);
      expect(restored.mediaType, 'video');
      expect(restored.copyright, 'NASA');
      expect(restored.title, 'Launch');
      expect(model.toMap()['url'], 'https://youtube.com/watch?v=abc123');
      expect(model.toMap()['thumbnail_url'], 'https://example.com/thumb.jpg');
    });

    test('round trips an image hd url separately from the preview', () {
      final model = ApodImageModel.fromMap({
        'date': '2024-01-20',
        'explanation': 'A nebula.',
        'hdurl': 'https://example.com/hd.jpg',
        'url': 'https://example.com/image.jpg',
        'title': 'Nebula',
        'media_type': 'image',
      });

      final restored = ApodImageModel.fromMap(model.toMap());

      expect(restored.hdImageUrl, 'https://example.com/hd.jpg');
      expect(restored.imageUrl, 'https://example.com/image.jpg');
    });
  });
}
