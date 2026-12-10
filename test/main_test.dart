import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/main.dart' as app;
import 'package:nasa_apod/src/domain/entities/apod_image.dart';
import 'package:nasa_apod/src/domain/entities/pagination.dart';
import 'package:nasa_apod/src/domain/usecase/apod_images_usecase.dart';
import 'package:nasa_apod/src/presentation/home/home_page.dart';

import 'src/presentation/test_home_cubit.dart';

void main() {
  testWidgets('bootstrap provides the use case and renders the app shell', (
    tester,
  ) async {
    Widget? renderedApp;

    await app.bootstrap(
      usecase: _PendingApodImagesUsecase(),
      appRunner: (widget) {
        renderedApp = widget;
      },
    );

    expect(renderedApp, isA<app.MyApp>());

    await tester.pumpWidget(renderedApp!);

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

class _PendingApodImagesUsecase extends ApodImagesUsecase {
  _PendingApodImagesUsecase() : super(NoopImagesRepository());

  @override
  Future<List<ApodImage>> call(Pagination pagination) {
    return Completer<List<ApodImage>>().future;
  }
}
