import 'api_endpoints.dart';

/// Runtime API configuration. Endpoints come from [ApiEndpoints].
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = ApiEndpoints.baseUrl;

  // Public endpoints
  static const String verifyLicense = ApiEndpoints.x77Auth; // POST
  static const String projectStatus = ApiEndpoints.projectStatus; // GET
  static const String freekeyStart = '/api/freekey/start'; // POST
  static const String freekeyStatus = '/api/freekey/status'; // GET ?token=
  static const String health = '/api/health'; // GET

  // Admin endpoints (session cookie required)
  static const String adminLogin = ApiEndpoints.adminLogin; // POST
  static const String otpSend = ApiEndpoints.otpSend; // POST
  static const String otpVerify = ApiEndpoints.otpVerify; // POST (web panel only)
  static const String verifyPhone = ApiEndpoints.verifyPhone; // POST
  static const String adminLogout = '/api/admin/logout'; // POST
  static const String adminSession = '/api/admin/session'; // GET
  static const String adminProjects = '/api/admin/projects'; // GET/POST/PATCH
  static const String adminKeys = '/api/admin/keys'; // GET/POST/PATCH
  static const String adminDevices = '/api/admin/devices'; // GET
  static const String adminLogs = '/api/admin/logs'; // GET
  static const String adminFreekeys = '/api/admin/freekeys'; // GET/PATCH
  static const String panel = '/api/panel'; // POST

  /// Session cookie name (verify against the backend session code).
  static const String sessionCookieName = 'xanouar_admin_session';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
