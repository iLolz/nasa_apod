import 'package:equatable/equatable.dart';

enum ApodMediaType { image, video, unknown }

class ApodImage extends Equatable {
  final String previewUrl;
  final String contentUrl;
  final String title;
  final String description;
  final DateTime date;
  final ApodMediaType mediaType;
  final String? copyright;

  const ApodImage({
    required this.previewUrl,
    required this.title,
    required this.description,
    required this.date,
    required this.mediaType,
    required this.contentUrl,
    this.copyright,
  });

  bool get isVideo => mediaType == ApodMediaType.video;

  bool get hasCopyright => copyright != null && copyright!.isNotEmpty;

  String get heroTag => '${date.toIso8601String()}|$title';

  bool get hasValidPreviewUrl {
    final uri = Uri.tryParse(previewUrl);

    return uri != null && uri.hasScheme && uri.hasAuthority;
  }

  bool get hasValidContentUrl {
    final uri = Uri.tryParse(contentUrl);

    return uri != null && uri.hasScheme && uri.hasAuthority;
  }

  @override
  List<Object?> get props => [
    previewUrl,
    contentUrl,
    title,
    description,
    date,
    mediaType,
    copyright,
  ];
}
