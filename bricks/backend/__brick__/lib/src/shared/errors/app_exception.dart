sealed class AppException implements Exception {
  final String code;
  final String message;

  const AppException({required this.code, required this.message});

  @override
  String toString() => '$code: $message';
}

/// 404 - Resource not found in the database
final class NotFoundException extends AppException {
  final String resource;

  const NotFoundException({required this.resource})
    : super(code: 'RESOURCE_NOT_FOUND', message: '$resource not found.');
}

/// 409 - Data duplication / general state conflict (e.g., PostgreSQL unique_violation 23505)
final class ConflictException extends AppException {
  final List<String> errors;

  const ConflictException({
    super.message = 'Resource conflict.',
    this.errors = const [],
  }) : super(code: 'CONFLICT');
}
