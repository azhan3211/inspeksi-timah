class ApiException implements Exception {
  ApiException({
    required this.statusCode,
    required this.message,
    this.errors = const {},
    this.stackTrace,
  });

  final int? statusCode;
  final String message;
  final Map<String, dynamic> errors;
  final StackTrace? stackTrace;

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message, errors: $errors)';
}
