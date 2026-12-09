import 'package:shared_preferences/shared_preferences.dart';

/// Persists the admin session token locally.
/// The server sets an HttpOnly cookie; the mobile client stores the token
/// value and re-sends it as a Cookie header.
class SessionStorage {
  static const _keyCookie = 'xanouar_session_cookie';
  static const _keyExpiry = 'xanouar_session_expiry';

  Future<void> saveSession(String cookieValue, String? expiresAt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCookie, cookieValue);
    if (expiresAt != null) {
      await prefs.setString(_keyExpiry, expiresAt);
    }
  }

  Future<void> setExpiry(String? expiresAt) async {
    if (expiresAt == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyExpiry, expiresAt);
  }

  Future<String?> getSessionCookie() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCookie);
  }

  Future<bool> isSessionValid() async {
    final prefs = await SharedPreferences.getInstance();
    final cookie = prefs.getString(_keyCookie);
    if (cookie == null || cookie.isEmpty) return false;
    final expiry = prefs.getString(_keyExpiry);
    if (expiry != null) {
      final dt = DateTime.tryParse(expiry);
      if (dt != null && dt.isBefore(DateTime.now())) return false;
    }
    return true;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCookie);
    await prefs.remove(_keyExpiry);
  }

  /// Extracts the cookie value from a (possibly comma-joined) Set-Cookie
  /// header. Returns '' when the server clears the cookie, null if absent.
  static String? extractTokenFromSetCookie(String? setCookie, String name) {
    if (setCookie == null || setCookie.isEmpty) return null;
    final m = RegExp('(?:^|[\\s,;])${RegExp.escape(name)}=([^;,\\s]*)')
        .firstMatch(setCookie);
    return m?.group(1);
  }
}
