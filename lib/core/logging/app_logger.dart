import 'dart:developer' as developer;

/// Small logging boundary so application code does not depend on a logging
/// package. A production logging backend can replace this implementation.
abstract interface class AppLogger {
  void debug(String message, {String? name, Object? error, StackTrace? stackTrace});
  void info(String message, {String? name});
  void warning(String message, {String? name, Object? error, StackTrace? stackTrace});
  void error(String message, {String? name, Object? error, StackTrace? stackTrace});
}

final class DeveloperAppLogger implements AppLogger {
  const DeveloperAppLogger();

  @override
  void debug(String message, {String? name, Object? error, StackTrace? stackTrace}) =>
      developer.log(message, name: name ?? 'Kotatsu', level: 500, error: error, stackTrace: stackTrace);

  @override
  void info(String message, {String? name}) =>
      developer.log(message, name: name ?? 'Kotatsu', level: 800);

  @override
  void warning(String message, {String? name, Object? error, StackTrace? stackTrace}) =>
      developer.log(message, name: name ?? 'Kotatsu', level: 900, error: error, stackTrace: stackTrace);

  @override
  void error(String message, {String? name, Object? error, StackTrace? stackTrace}) =>
      developer.log(message, name: name ?? 'Kotatsu', level: 1000, error: error, stackTrace: stackTrace);
}
