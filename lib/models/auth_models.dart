/// Session status from GET /api/admin/session
class SessionStatus {
  final bool configured;
  final bool authenticated;
  final bool locked;
  final String? lockReason;

  const SessionStatus({
    required this.configured,
    required this.authenticated,
    required this.locked,
    this.lockReason,
  });

  factory SessionStatus.fromJson(Map<String, dynamic> json) => SessionStatus(
        configured: json['configured'] as bool? ?? false,
        authenticated: json['authenticated'] as bool? ?? false,
        locked: json['locked'] as bool? ?? false,
        lockReason: json['lockReason'] as String?,
      );
}

/// Login response from POST /api/admin/login
class LoginResult {
  final bool ok;
  final String? expiresAt;
  final String? error;

  const LoginResult({required this.ok, this.expiresAt, this.error});

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
        ok: json['ok'] as bool? ?? false,
        expiresAt: json['expiresAt'] as String?,
        error: json['error'] as String?,
      );
}

bool _asBool(dynamic v, {bool fallback = false}) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v.toLowerCase() == 'true' || v == '1';
  return fallback;
}

/// License verification result from POST /api/x77-auth
class VerifyResult {
  final bool valid;
  final String? key;
  final String? hwid;
  final String? expiry;

  /// Lower-case reason code: ok, missing_key, not_found, banned, revoked,
  /// expired, hwid_mismatch, rate_limited, server_error, ...
  final String reason;
  final String? message;
  final Duration? retryAfter;

  const VerifyResult({
    required this.valid,
    this.key,
    this.hwid,
    this.expiry,
    required this.reason,
    this.message,
    this.retryAfter,
  });

  factory VerifyResult.fromJson(Map<String, dynamic> json) {
    final valid = _asBool(json['valid']);
    final reason = json['reason']?.toString();
    return VerifyResult(
      valid: valid,
      key: json['key']?.toString(),
      hwid: json['hwid']?.toString(),
      expiry: json['expiry']?.toString(),
      reason: (reason == null || reason.isEmpty)
          ? (valid ? 'ok' : 'unknown')
          : reason.toLowerCase(),
      message: json['message']?.toString() ?? json['error']?.toString(),
    );
  }

  bool get isLifetime {
    final e = expiry?.toLowerCase();
    return e == null || e.isEmpty || e == 'lifetime' || e == 'null';
  }

  /// Parses ISO-8601 or epoch (seconds / milliseconds) expiry values.
  DateTime? get expiryDate {
    if (isLifetime) return null;
    final e = expiry!;
    final n = num.tryParse(e);
    if (n != null) {
      final ms = n > 1e12 ? n.toInt() : (n * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }
    return DateTime.tryParse(e);
  }
}

/// Project status from GET /api/project/status
class ProjectStatus {
  final bool enabled;
  final String message;
  final String latestVersion;
  final String updateUrl;

  const ProjectStatus({
    required this.enabled,
    required this.message,
    required this.latestVersion,
    required this.updateUrl,
  });

  factory ProjectStatus.fromJson(Map<String, dynamic> json) {
    final raw = json['project'];
    final p = raw is Map<String, dynamic> ? raw : json;
    String str(List<String> keys) {
      for (final k in keys) {
        final v = p[k];
        if (v != null && v.toString().isNotEmpty) return v.toString();
      }
      return '';
    }

    return ProjectStatus(
      // If the field is missing on a successful response, treat as enabled.
      enabled: _asBool(p['enabled'], fallback: true),
      message: str(['message', 'announcement']),
      latestVersion: str(['latestVersion', 'latest_version']),
      updateUrl: str(['updateUrl', 'update_url']),
    );
  }
}
