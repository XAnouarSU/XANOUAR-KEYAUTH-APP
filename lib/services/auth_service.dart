import '../config/api_config.dart';
import '../core/errors/api_exception.dart';
import '../models/auth_models.dart';
import 'api_client.dart';
import 'session_storage.dart';

class AuthService {
  final ApiClient _client;
  final SessionStorage _storage;

  AuthService({required ApiClient client, required SessionStorage storage})
      : _client = client,
        _storage = storage;

  /// GET /api/admin/session
  Future<SessionStatus> getSessionStatus() async {
    final body = await _client.get(ApiConfig.adminSession);
    return SessionStatus.fromJson(body);
  }

  /// POST /api/admin/login. The cookie is captured by [ApiClient].
  Future<LoginResult> login(String password) async {
    final body = await _client.post(
      ApiConfig.adminLogin,
      {'password': password},
      withCookie: false,
    );
    final result = LoginResult.fromJson(body);
    if (result.ok) {
      final saved = await _storage.getSessionCookie();
      if (saved == null || saved.isEmpty) {
        throw const ApiException(
          type: ApiErrorType.unauthorized,
          message: 'Signed in, but no session cookie was returned. '
              'Check ApiConfig.sessionCookieName.',
          statusCode: 200,
        );
      }
      await _storage.setExpiry(result.expiresAt);
    }
    return result;
  }

  /// POST /api/admin/logout, then always clear the local session.
  Future<void> logout() async {
    try {
      await _client.post(ApiConfig.adminLogout, {});
    } on ApiException {
      // Server unreachable or session already gone: still sign out locally.
    } finally {
      await _storage.clear();
    }
  }

  Future<bool> hasValidSession() => _storage.isSessionValid();

  /// POST /api/auth/verify-phone — third ownership layer.
  /// Requires the session cookie issued by the Telegram layer.
  Future<Map<String, dynamic>> verifyPhone(String phoneNumber) async {
    final body = await _client.post(ApiConfig.verifyPhone, {'phone': phoneNumber});
    return Map<String, dynamic>.from(body);
  }

  /// POST /api/auth/otp/send — delivers a 6-digit code via the Telegram bot.
  Future<Map<String, dynamic>> sendOtp(String phoneNumber) async {
    final body = await _client.post(ApiConfig.otpSend, {'phone': phoneNumber});
    return Map<String, dynamic>.from(body);
  }

  /// POST /api/auth/otp/verify — checks the code; ApiClient captures the
  /// Set-Cookie session automatically in _handle().
  Future<Map<String, dynamic>> verifyOtp(String phoneNumber, String code) async {
    final body = await _client
        .post(ApiConfig.otpVerify, {'phone': phoneNumber, 'code': code});
    return Map<String, dynamic>.from(body);
  }
}
