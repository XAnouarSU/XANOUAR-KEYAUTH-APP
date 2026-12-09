/// Input validators mirroring server-side rules from WEBSITE-AUTH-API-SRC.
class Validators {
  Validators._();

  /// Project public key: XKS_ + 24-64 of [A-Za-z0-9_-]
  static bool isProjectKey(String v) =>
      RegExp(r'^XKS_[A-Za-z0-9_-]{24,64}$').hasMatch(v.trim());

  /// License key: 1-128 chars
  static bool isLicenseKey(String v) {
    final t = v.trim();
    return t.isNotEmpty && t.length <= 128;
  }

  /// Custom key: starts alnum, 6-128 of [A-Z0-9_-]
  static bool isCustomKey(String v) =>
      RegExp(r'^[A-Z0-9][A-Z0-9_-]{5,127}$').hasMatch(v.trim().toUpperCase());

  /// Version: 1-50, starts alnum, then [A-Za-z0-9._+-]
  static bool isVersion(String v) =>
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9._+-]{0,49}$').hasMatch(v.trim());

  /// HTTPS URL without embedded credentials (empty = allowed/optional)
  static bool isHttpsUrl(String v) {
    if (v.trim().isEmpty) return true;
    final uri = Uri.tryParse(v.trim());
    if (uri == null || uri.scheme != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    return true;
  }

  static String? required(String? v, [String msg = 'This field is required']) =>
      (v == null || v.trim().isEmpty) ? msg : null;
}
