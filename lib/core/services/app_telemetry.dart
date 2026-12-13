import 'dart:developer' as developer;

/// Single telemetry boundary for product analytics and crash reporting.
///
/// It intentionally has no vendor credentials in source. Once Firebase is
/// configured, this boundary can forward the same events/errors to Analytics
/// and Crashlytics without touching feature/business code.
class AppTelemetry {
  AppTelemetry._();

  static void event(String name, [Map<String, Object?> parameters = const {}]) {
    developer.log(
      'event=$name ${parameters.isEmpty ? '' : parameters}',
      name: 'BHM.Analytics',
    );
  }

  static void error(
    Object error,
    StackTrace stackTrace, {
    String reason = 'uncaught_error',
    bool fatal = false,
  }) {
    developer.log(
      reason,
      name: 'BHM.CrashReporting',
      error: error,
      stackTrace: stackTrace,
      level: fatal ? 1000 : 900,
    );
  }
}
