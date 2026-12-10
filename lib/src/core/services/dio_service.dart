import 'package:dio/dio.dart';

import 'app_config.dart';

class DioService {
  final AppConfig _config;

  const DioService(this._config);

  Dio setup() {
    return Dio(
      BaseOptions(
        baseUrl: _config.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        queryParameters: {'api_key': _config.apiKey},
      ),
    );
  }
}
