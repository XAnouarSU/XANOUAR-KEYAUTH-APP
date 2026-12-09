/// Single source of truth for the backend at https://xanouarsu.ccwu.cc
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://xanouarsu.ccwu.cc';

  // Paths (joined to baseUrl by ApiClient)
  static const String x77Auth = '/api/x77-auth';
  static const String projectStatus = '/api/project/status';
  static const String adminLogin = '/api/admin/login';
  static const String githubAuth = '/api/auth/github';
  static const String githubCallback = '/api/auth/github/callback';
  static const String telegramAuth = '/api/auth/telegram';
  static const String otpSend = '/api/auth/otp/send';
  static const String otpVerify = '/api/auth/otp/verify';
  static const String githubAuthApp = '/api/auth/github?source=app';
  static const String verifyPhone = '/api/auth/verify-phone';
  // Full URLs
  static const String x77AuthUrl = '$baseUrl$x77Auth';
  static const String projectStatusUrl = '$baseUrl$projectStatus';
  static const String adminLoginUrl = '$baseUrl$adminLogin';
  static const String githubAuthUrl = '$baseUrl$githubAuth';
  static const String githubCallbackUrl = '$baseUrl$githubCallback';
  static const String telegramAuthUrl = '$baseUrl$telegramAuth';
  static const String otpSendUrl = '$baseUrl$otpSend';
  static const String otpVerifyUrl = '$baseUrl$otpVerify';
}
