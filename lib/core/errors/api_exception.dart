/// Typed API exception. Reason codes are matched case-insensitively, so both
/// `HWID_MISMATCH` (legacy) and `hwid_mismatch` (x77-auth) work.
enum ApiErrorType {
  network,
  invalidJson,
  missingKeyOrHwid,
  invalidProject,
  projectNotFound,
  projectDisabled,
  projectExpired,
  invalidKey,
  expired,
  revoked,
  banned,
  hwidMismatch,
  rateLimited,
  databaseNotConfigured,
  serverError,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  locked,
  unknown,
}

class ApiException implements Exception {
  final ApiErrorType type;
  final String message;
  final int statusCode;
  final String? reason;
  final Duration? retryAfter;

  const ApiException({
    required this.type,
    required this.message,
    required this.statusCode,
    this.reason,
    this.retryAfter,
  });

  factory ApiException.network(
          [String message = 'Network error. Check your connection.']) =>
      ApiException(type: ApiErrorType.network, message: message, statusCode: 0);

  factory ApiException.fromResponse(int status, String? reason, String message,
      {Duration? retryAfter}) {
    final r = reason?.toUpperCase();
    ApiErrorType byReason() => switch (r) {
          'INVALID_JSON' => ApiErrorType.invalidJson,
          'MISSING_KEY_OR_HWID' || 'MISSING_KEY' || 'MISSING_HWID' =>
            ApiErrorType.missingKeyOrHwid,
          'INVALID_PROJECT' => ApiErrorType.invalidProject,
          'PROJECT_NOT_FOUND' => ApiErrorType.projectNotFound,
          'PROJECT_DISABLED' => ApiErrorType.projectDisabled,
          'PROJECT_EXPIRED' => ApiErrorType.projectExpired,
          'INVALID_KEY' || 'NOT_FOUND' => ApiErrorType.invalidKey,
          'EXPIRED' => ApiErrorType.expired,
          'REVOKED' => ApiErrorType.revoked,
          'BANNED' => ApiErrorType.banned,
          'HWID_MISMATCH' => ApiErrorType.hwidMismatch,
          'RATE_LIMITED' => ApiErrorType.rateLimited,
          'SERVER_ERROR' => ApiErrorType.serverError,
          _ => ApiErrorType.unknown,
        };

    final known = byReason();
    final type = known != ApiErrorType.unknown
        ? known
        : switch (status) {
            400 => ApiErrorType.unknown,
            401 => ApiErrorType.unauthorized,
            403 => ApiErrorType.forbidden,
            404 => ApiErrorType.notFound,
            409 => ApiErrorType.conflict,
            423 => ApiErrorType.locked,
            429 => ApiErrorType.rateLimited,
            503 => ApiErrorType.databaseNotConfigured,
            >= 500 => ApiErrorType.serverError,
            _ => ApiErrorType.unknown,
          };
    return ApiException(
        type: type,
        message: message,
        statusCode: status,
        reason: reason,
        retryAfter: retryAfter);
  }

  @override
  String toString() => 'ApiException($statusCode, $reason): $message';
}
