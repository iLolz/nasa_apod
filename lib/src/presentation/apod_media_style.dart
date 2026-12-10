import 'package:flutter/material.dart';

import '../domain/entities/apod_image.dart';

IconData apodMediaIcon(ApodMediaType mediaType) {
  return switch (mediaType) {
    ApodMediaType.image => Icons.image_outlined,
    ApodMediaType.video => Icons.play_circle_outline,
    ApodMediaType.unknown => Icons.help_outline,
  };
}

String apodMediaLabel(ApodMediaType mediaType) {
  return switch (mediaType) {
    ApodMediaType.image => 'Image',
    ApodMediaType.video => 'Video',
    ApodMediaType.unknown => 'Unknown',
  };
}
