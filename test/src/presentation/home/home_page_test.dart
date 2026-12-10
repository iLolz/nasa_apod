import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_apod/src/domain/entities/apod_image.dart';
import 'package:nasa_apod/src/domain/entities/pagination.dart';
import 'package:nasa_apod/src/domain/usecase/apod_images_usecase.dart';
import 'package:nasa_apod/src/presentation/home/home_cubit.dart';
import 'package:nasa_apod/src/presentation/home/home_page.dart';

import '../test_home_cubit.dart';

void main() {
  testWidgets('HomePage loads images from the provided use case', (
    tester,
  ) async {
    final usecase = _CountingApodImagesUsecase();

    await tester.pumpWidget(
      RepositoryProvider<ApodImagesUsecase>.value(
        value: usecase,
        child: const MaterialApp(home: HomePage()),
      ),
    );

    expect(usecase.calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('each HomePage creates its own cubit', (tester) async {
    await tester.pumpWidget(
      RepositoryProvider<ApodImagesUsecase>.value(
        value: _CountingApodImagesUsecase(),
        child: const MaterialApp(
          home: Row(
            children: [
              Expanded(child: HomePage()),
              Expanded(child: HomePage()),
            ],
          ),
        ),
      ),
    );

    final cubits = tester
        .elementList(find.byType(CircularProgressIndicator))
        .map((element) => element.read<HomeCubit>())
        .toList();

    expect(cubits, hasLength(2));
    expect(identical(cubits[0], cubits[1]), isFalse);
  });
}

class _CountingApodImagesUsecase extends ApodImagesUsecase {
  _CountingApodImagesUsecase() : super(NoopImagesRepository());

  int calls = 0;

  @override
  Future<List<ApodImage>> call(Pagination pagination) {
    calls++;
    return Completer<List<ApodImage>>().future;
  }
}
