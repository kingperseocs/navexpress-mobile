/// Build-time settings, from config/dev.json (--dart-define-from-file).
///
/// Everything here ends up readable inside the APK: only public values such
/// as the server's address. Keys and passwords live in the POS server.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}
