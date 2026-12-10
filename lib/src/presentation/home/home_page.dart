import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecase/apod_images_usecase.dart';
import 'home_cubit.dart';
import 'home_state.dart';
import 'widgets/custom_error.dart';
import 'widgets/loaded/loaded_state_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocProvider<HomeCubit>(
          create: (context) =>
              HomeCubit(context.read<ApodImagesUsecase>())..getImages(),
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, HomeState state) {
              if (state.isInitialLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.hasInitialError) {
                return const CustomError();
              }

              return const LoadedStateWidget();
            },
          ),
        ),
      ),
    );
  }
}
