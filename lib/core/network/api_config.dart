/// Environment and backend integration configuration.
/// No backend endpoints are invented here; base URLs are supplied at build/runtime.
class ApiConfig {
  ApiConfig._();

  static const bool useMockData = bool.fromEnvironment(
    'ASTROMETT_USE_MOCK',
    defaultValue: true,
  );

  static const String baseUrl = String.fromEnvironment(
    'ASTROMETT_API_BASE_URL',
    defaultValue: 'https://api.astromett.invalid',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'ASTROMETT_WS_BASE_URL',
    defaultValue: 'wss://api.astromett.invalid',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
