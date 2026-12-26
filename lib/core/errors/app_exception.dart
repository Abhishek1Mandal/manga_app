/// Base class for expected application failures that can be presented safely.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => message;
}

final class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.cause, super.stackTrace});
}

final class RepositoryException extends AppException {
  const RepositoryException(super.message, {super.cause, super.stackTrace});
}
