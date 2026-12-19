/// Environment configuration for MyWorkout.
///
/// The active environment is selected at build/run time with:
///   flutter run --dart-define=APP_ENV=development
///   flutter run --dart-define=APP_ENV=staging
///   flutter build apk --release --dart-define=APP_ENV=production
///
/// When [AppConfig._defineKey] is not provided, [AppEnvironment.development]
/// is used as the default.
library;

enum AppEnvironment {
  development,
  staging,
  production;

  bool get isProduction => this == AppEnvironment.production;
}

/// Centralized, environment-scoped application settings.
class AppConfig {
  AppConfig._(this.environment);

  static const String _defineKey = 'APP_ENV';

  static AppConfig? _instance;

  /// The active environment for this build.
  final AppEnvironment environment;

  /// The single app-wide config instance.
  static AppConfig get instance => _instance ??= _fromEnvironment();

  /// Lowercase environment name, e.g. "production".
  String get name => environment.name;

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProduction => environment == AppEnvironment.production;

  /// Whether dummy data may be seeded and shown in this environment.
  ///
  /// Dummy data is enabled for development and staging, and disabled in
  /// production.
  bool get allowDummyData => !isProduction;

  static AppConfig _fromEnvironment() {
    const raw = String.fromEnvironment(_defineKey, defaultValue: 'development');
    final environment = AppEnvironment.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AppEnvironment.development,
    );
    return AppConfig._(environment);
  }

  /// Test hook to force a specific environment. Not for use in app code.
  static void overrideForTesting(AppEnvironment environment) {
    _instance = AppConfig._(environment);
  }
}
