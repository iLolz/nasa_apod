import '../../core/utils/formatters.dart';
import '../../domain/entities/apod_image.dart';

class ApodImageModel {
  final DateTime date;
  final String explanation;
  final String hdImageUrl;
  final String title;
  final String mediaType;
  final String imageUrl;
  final String? copyright;

  const ApodImageModel({
    required this.date,
    required this.explanation,
    required this.hdImageUrl,
    required this.title,
    required this.mediaType,
    required this.imageUrl,
    this.copyright,
  });

  factory ApodImageModel.fromMap(Map<String, dynamic> json) {
    String stringValue(String key) => (json[key] as String?)?.trim() ?? '';

    String hdUrl() {
      if (json['media_type'] == 'video') {
        return stringValue('url');
      }

      final hdUrl = stringValue('hdurl');

      if (hdUrl.isNotEmpty) {
        return hdUrl;
      }

      return stringValue('url');
    }

    String url() {
      if (json['media_type'] == 'video') {
        final thumbnailUrl = stringValue('thumbnail_url');

        if (thumbnailUrl.isNotEmpty) {
          return thumbnailUrl;
        }

        return '';
      }

      return stringValue('url');
    }

    final copyright = stringValue('copyright');

    return ApodImageModel(
      date: DateTime.parse(json['date'] as String),
      explanation: stringValue('explanation'),
      hdImageUrl: hdUrl(),
      title: stringValue('title'),
      mediaType: stringValue('media_type'),
      imageUrl: url(),
      copyright: copyright.isEmpty ? null : copyright,
    );
  }

  ApodImage toEntity() {
    return ApodImage(
      date: date,
      description: explanation,
      previewUrl: imageUrl,
      title: title,
      mediaType: switch (mediaType) {
        'image' => ApodMediaType.image,
        'video' => ApodMediaType.video,
        _ => ApodMediaType.unknown,
      },
      contentUrl: hdImageUrl,
      copyright: copyright,
    );
  }

  Map<String, dynamic> toMap() {
    final isVideo = mediaType == 'video';

    return {
      'date': Formatters.toYMD(date),
      'explanation': explanation,
      'title': title,
      'media_type': mediaType,
      'url': isVideo ? hdImageUrl : imageUrl,
      if (isVideo) 'thumbnail_url': imageUrl,
      if (!isVideo) 'hdurl': hdImageUrl,
      if (copyright != null) 'copyright': copyright,
    };
  }
}
