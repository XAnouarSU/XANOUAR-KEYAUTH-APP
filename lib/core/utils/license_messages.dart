import '../../models/auth_models.dart';

/// Human-readable text for every x77-auth failure reason.
class LicenseMessages {
  LicenseMessages._();

  static ({String title, String detail}) describe(VerifyResult r) {
    final server = (r.message ?? '').trim();
    String d(String fallback) => server.isNotEmpty ? server : fallback;
    return switch (r.reason) {
      'missing_key' => (title: 'KEY REQUIRED', detail: d('Enter a license key.')),
      'not_found' => (
          title: 'KEY NOT FOUND',
          detail: d('This license key does not exist for the selected project.')
        ),
      'banned' => (
          title: 'KEY BANNED',
          detail: d('This license has been banned.')
        ),
      'revoked' => (
          title: 'KEY REVOKED',
          detail: d('This license has been revoked.')
        ),
      'expired' => (
          title: 'LICENSE EXPIRED',
          detail: d('This license is past its expiry date.')
        ),
      'hwid_mismatch' => (
          title: 'HWID MISMATCH',
          detail: d('This key is bound to a different device.')
        ),
      'rate_limited' => (
          title: 'RATE LIMITED',
          detail: r.retryAfter != null
              ? 'Too many attempts. Retry in ${r.retryAfter!.inSeconds}s.'
              : d('Too many attempts. Try again later.')
        ),
      'server_error' => (
          title: 'SERVER ERROR',
          detail: d('The server could not process the request.')
        ),
      _ => (
          title: r.reason.toUpperCase().replaceAll('_', ' '),
          detail: d('Verification failed.')
        ),
    };
  }
}
