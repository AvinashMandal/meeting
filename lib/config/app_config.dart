/// Assessment API and runtime flags. Never commit real keys — use `--dart-define`.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://assess.hipster-dev.com/api',
  );

  /// Required for release/debug runs against the assessment backend.
  static const String assessmentApiKey = String.fromEnvironment(
    'ASSESSMENT_API_KEY',
    defaultValue: '',
  );

  static bool get hasApiKey => assessmentApiKey.isNotEmpty;

  /// When false, [logger] in [package:meeting/logger.dart] redacts join payloads.
  static const bool _release = bool.fromEnvironment('dart.vm.product');
  static bool get isDebugMode => !_release;
}
