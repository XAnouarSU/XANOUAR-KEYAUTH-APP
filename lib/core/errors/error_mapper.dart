import 'api_exception.dart';

/// Maps ApiException values to human-readable, user-facing messages
/// matching the tone of the web dashboard.
class ErrorMapper {
  ErrorMapper._();

  static String messageFor(ApiException e) {
    if (e.type == ApiErrorType.network) return e.message;
    if (e.message.isNotEmpty) return e.message;
    return switch (e.type) {
      ApiErrorType.unauthorized => 'Admin session required. Sign in again.',
      ApiErrorType.forbidden => 'Same-origin request required.',
      ApiErrorType.locked => 'Control panel is locked remotely.',
      ApiErrorType.rateLimited => 'Too many requests. Try again later.',
      ApiErrorType.databaseNotConfigured => 'Server database settings are missing.',
      ApiErrorType.serverError => 'Server error. Try again shortly.',
      _ => 'Unexpected error occurred.',
    };
  }

  static bool isAuthError(ApiException e) =>
      e.type == ApiErrorType.unauthorized || e.statusCode == 401;
}
