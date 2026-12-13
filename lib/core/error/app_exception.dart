/// Base exception for expected application errors.
class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// An error returned by a remote API, optionally carrying its HTTP status code.
class ApiException extends AppException {
  final int? statusCode;

  const ApiException(super.message, {this.statusCode});
}
