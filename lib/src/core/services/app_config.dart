import '../utils/exceptions.dart';

class AppConfig {
  final String baseUrl;
  final String apiKey;

  const AppConfig({required this.baseUrl, required this.apiKey});

  factory AppConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment('baseUrl');
    const apiKey = String.fromEnvironment('apiKey');

    if (baseUrl.isEmpty || apiKey.isEmpty) {
      throw ConfigurationException(
        'apiKey and baseUrl must be provided with --dart-define.',
      );
    }

    return const AppConfig(baseUrl: baseUrl, apiKey: apiKey);
  }
}
