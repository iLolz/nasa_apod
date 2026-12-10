import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/domain/entities/apod_image.dart';
import 'package:nasa_apod/src/presentation/details/details_page.dart';

import '../test_home_cubit.dart';

void main() {
  testWidgets('DetailsPage shows the date, media type and copyright', (
    tester,
  ) async {
    final image = testImage(title: 'Nebula', copyright: 'NASA / ESA');

    await tester.pumpWidget(MaterialApp(home: DetailsPage(image: image)));

    expect(find.text('Nebula'), findsWidgets);
    expect(find.text('20/01/2024'), findsOneWidget);
    expect(find.text('Image'), findsOneWidget);
    expect(find.text('NASA / ESA'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('About this capture'), 200);

    expect(find.text('About this capture'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
  });

  testWidgets('DetailsPage labels unknown media separately', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DetailsPage(
          image: testImage(title: 'Signal', mediaType: ApodMediaType.unknown),
        ),
      ),
    );

    expect(find.text('Unknown'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline), findsOneWidget);
  });
}
