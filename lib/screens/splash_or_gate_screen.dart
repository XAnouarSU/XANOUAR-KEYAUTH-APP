import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/error_banner_card.dart';

/// Gate: restores the saved session from the server and routes accordingly.
class SplashOrGateScreen extends StatefulWidget {
  const SplashOrGateScreen({super.key});

  @override
  State<SplashOrGateScreen> createState() => _SplashOrGateScreenState();
}

class _SplashOrGateScreenState extends State<SplashOrGateScreen> {
  ApiException? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final status = await AppServices.auth.getSessionStatus();
      if (!mounted) return;
      if (!status.configured) {
        setState(() {
          _loading = false;
          _error = const ApiException(
            type: ApiErrorType.databaseNotConfigured,
            message: 'Server authentication is not configured.',
            statusCode: 503,
          );
        });
        return;
      }
      Navigator.of(context).pushReplacementNamed(
          status.authenticated ? AppRoutes.dashboard : AppRoutes.login);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                    'assets/images/logo.png',
                    width: 96,
                    height: 96,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.shield_outlined,
                        size: 56,
                        color: AppColors.accentBright),
                  ),
              const SizedBox(height: 16),
              Text('XANOUARSU AUTH SYSTEM',
                  style: AppTypography.h2.copyWith(letterSpacing: 2)),
              const SizedBox(height: 28),
              if (_loading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.accentBright),
                ),
              if (_error != null) ...[
                ErrorBannerCard(error: _error!, onRetry: _checkSession),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(AppRoutes.login),
                  child: const Text('GO TO SIGN IN'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
