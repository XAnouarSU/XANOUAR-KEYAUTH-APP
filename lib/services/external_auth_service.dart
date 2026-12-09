import 'package:url_launcher/url_launcher.dart';
import '../config/api_endpoints.dart';

/// Opens the web sign-in flows in the system browser.
class ExternalAuthService {
  /// GET /api/auth/github -> GitHub OAuth -> /api/auth/github/callback
  Future<bool> openGithub() => _open(ApiEndpoints.githubAuthUrl);

  /// Telegram login runs on the web page (widget payload -> POST /api/auth/telegram).
  Future<bool> openTelegram() => _open(ApiEndpoints.baseUrl);

  Future<bool> openUrl(String url) => _open(url);

  Future<bool> _open(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null || uri.scheme != 'https') return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
