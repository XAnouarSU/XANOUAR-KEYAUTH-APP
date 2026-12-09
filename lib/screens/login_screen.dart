import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app.dart';
import '../config/api_endpoints.dart';
import '../config/app_routes.dart';
import '../config/api_config.dart';
import '../core/errors/api_exception.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/neon_or_accent_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AppLinks _links = AppLinks();
  late final StreamSubscription<Uri> _sub;
  int _step = 1;
  String _githubUsername = '';
  String _githubAvatar = '';
  final _phoneCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _sub = _links.uriLinkStream.listen(_onDeepLink);
  }

  Future<void> _onDeepLink(Uri uri) async {
    if (uri.scheme != 'xanouarkeyauth' || uri.host != 'auth') return;
    final token = uri.queryParameters['token'];
    final provider = uri.queryParameters['provider'] ?? '';
    if (token == null || token.isEmpty) return;
    await AppServices.session.saveSession(
      '${ApiConfig.sessionCookieName}=$token',
      null,
    );
    if (!mounted) return;
    setState(() {
      _error = null;
      if (provider == 'github') {
        _githubUsername = uri.queryParameters['username'] ?? '';
        _githubAvatar = uri.queryParameters['avatar'] ?? '';
        _step = 2;
      } else if (provider == 'telegram') {
        _step = 3;
      }
    });
  }

  Future<void> _openExternal(String rawUrl) async {
    var url = rawUrl.trim();
    if (!url.startsWith('https://') && !url.startsWith('http://')) {
      url = '${ApiEndpoints.baseUrl}${url.startsWith('/') ? '' : '/'}$url';
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return;
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        setState(() => _error = ApiException(
              type: ApiErrorType.unauthorized,
              message: 'No browser available: $url',
              statusCode: 503,
            ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = ApiException(
              type: ApiErrorType.unauthorized,
              message: 'Browser launch failed: $e',
              statusCode: 503,
            ));
      }
    }
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) {
      setState(() => _error = const ApiException(
            type: ApiErrorType.unauthorized,
            message: 'Enter your phone number.',
            statusCode: 400,
          ));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AppServices.auth.sendOtp(phone);
      if (!mounted) return;
      if (res['ok'] == true) {
        setState(() {
          _loading = false;
          _otpSent = true;
        });
      } else {
        _fail(ApiException(
          type: ApiErrorType.forbidden,
          message: (res['error'] ?? 'Could not send the code.').toString(),
          statusCode: 403,
        ));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      _fail(e);
    }
  }

  Future<void> _verifyOtp() async {
    final phone = _phoneCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    if (phone.isEmpty || !RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = const ApiException(
            type: ApiErrorType.unauthorized,
            message: 'Phone number and 6-digit code are required.',
            statusCode: 400,
          ));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AppServices.auth.verifyOtp(phone, code);
      if (!mounted) return;
      if (res['ok'] == true) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
      } else {
        _fail(ApiException(
          type: ApiErrorType.forbidden,
          message: (res['error'] ?? 'Invalid code.').toString(),
          statusCode: 403,
        ));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      _fail(e);
    }
  }

  void _fail(ApiException e) => setState(() {
        _loading = false;
        _error = e;
      });

  Widget _profileChip() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lineBright),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _githubAvatar.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _githubAvatar,
                      width: 34,
                      height: 34,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.code, size: 20, color: AppColors.accentBright),
                    ),
                  )
                : const Icon(Icons.code, size: 20, color: AppColors.accentBright),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('GitHub verified', style: AppTypography.monoTiny),
                  Text(_githubUsername.isEmpty ? 'XAnouarSU' : _githubUsername,
                      style: AppTypography.body
                          .copyWith(fontSize: 12, color: AppColors.text)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.verified,
                size: 16, color: AppColors.accentBright),
          ],
        ),
      );

  Widget _layerButton(IconData icon, String label, VoidCallback onTap) =>
      OutlinedButton.icon(
        onPressed: _loading ? null : onTap,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.lineBright),
            minimumSize: const Size.fromHeight(46)),
      );

  @override
  void dispose() {
    _sub.cancel();
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Image.asset(
                    'assets/images/logo.png',
                    width: 80,
                    height: 80,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.shield_outlined,
                        size: 48,
                        color: AppColors.accentBright),
                  )),
                  const SizedBox(height: 18),
                  Text('Layer $_step of 3',
                      textAlign: TextAlign.center, style: AppTypography.h1),
                  const SizedBox(height: 6),
                  Text(
                    _step == 1
                        ? 'Step 1 — authorize your GitHub account in the browser.'
                        : _step == 2
                            ? 'Step 2 — confirm the Telegram request in your account.'
                            : 'Step 3 — confirm the phone number on this account.',
                    textAlign: TextAlign.center,
                    style: AppTypography.muted.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 26),
                  GlassPanel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_error != null) ...[
                          ErrorBannerCard(
                            error: _error!,
                            onDismiss: () => setState(() => _error = null),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_step == 1)
                          _layerButton(
                              Icons.code, 'OPEN BROWSER — GITHUB', () {
                            _openExternal(ApiEndpoints.githubAuthApp);
                          }),
                        if (_step == 2) ...[
                          _profileChip(),
                          const SizedBox(height: 14),
                          _layerButton(
                              Icons.send_outlined, 'OPEN BROWSER — TELEGRAM', () {
                            _openExternal('${ApiEndpoints.baseUrl}/auth?source=app');
                          }),
                        ],
                        if (_step == 3) ...[
                          CustomTextField(
                            label: 'Phone number',
                            hint: '+XXX XXX XXX XXX',
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 18),
                          if (!_otpSent)
                            NeonButton(
                              label: 'SEND CODE',
                              loading: _loading,
                              onPressed: _sendOtp,
                            )
                          else ...[
                            Text(
                              'A 6-digit code was sent to your Telegram.',
                              textAlign: TextAlign.center,
                              style: AppTypography.muted
                                  .copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 14),
                            CustomTextField(
                              label: 'Login code',
                              hint: '123456',
                              controller: _codeCtrl,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 18),
                            NeonButton(
                              label: 'VERIFY ACCOUNT',
                              loading: _loading,
                              onPressed: _verifyOtp,
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _loading ? null : _sendOtp,
                              child: Text(
                                'RESEND CODE',
                                style: AppTypography.body.copyWith(
                                  fontSize: 12,
                                  color: AppColors.accentBright,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}