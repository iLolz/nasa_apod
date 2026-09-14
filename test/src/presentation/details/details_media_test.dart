import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/domain/entities/apod_image.dart';
import 'package:nasa_apod/src/presentation/details/widgets/details_media.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

void main() {
  for (final contentUrl in ['', 'https://example.com/movie.mp4']) {
    testWidgets('Video without a YouTube ID renders fallback: $contentUrl', (
      tester,
    ) async {
      final image = ApodImage(
        previewUrl: '',
        contentUrl: contentUrl,
        title: 'Video',
        description: '',
        date: DateTime(2026, 9, 14),
        displayDate: '14/09/2026',
        mediaType: ApodMediaType.video,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DetailsMedia(image: image)),
        ),
      );
      await tester.pump();

      expect(find.byType(YoutubePlayer), findsNothing);
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
