import '../config/api_config.dart';
import '../core/errors/api_exception.dart';
import '../models/auth_models.dart';
import 'api_client.dart';

/// License + HWID verification against POST /api/x77-auth.
class LicenseService {
  final ApiClient _client;
  LicenseService({required ApiClient client}) : _client = client;

  /// Returns a [VerifyResult] for both success and every structured failure
  /// (2xx with valid:false, or 4xx/5xx carrying a `reason`). Throws
  /// [ApiException] only for network/timeout/unparseable failures.
  Future<VerifyResult> verify({
    required String key,
    required String hwid,
    String? projectKey,
  }) async {
    try {
      final body = await _client.post(
        ApiConfig.verifyLicense,
        {
          'key': key,
          'hwid': hwid,
          if (projectKey != null && projectKey.isNotEmpty)
            'projectKey': projectKey,
        },
        withCookie: false,
      );
      return VerifyResult.fromJson(body);
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.network) rethrow;
      final reason = (e.reason != null && e.reason!.isNotEmpty)
          ? e.reason!.toLowerCase()
          : (e.type == ApiErrorType.rateLimited ? 'rate_limited' : '');
      if (reason.isEmpty) rethrow;
      return VerifyResult(
        valid: false,
        reason: reason,
        message: e.message == 'Request failed.' ? null : e.message,
        retryAfter: e.retryAfter,
      );
    }
  }
}
