import 'package:flutter/material.dart';
import '../app.dart';
import '../config/api_config.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/auth_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/neon_or_accent_button.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SessionStatus? _session;
  ApiException? _error;
  bool _loading = true;
  bool _checking = false;
  String? _health;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final s = await AppServices.auth.getSessionStatus();
      if (!mounted) return;
      setState(() {
        _session = s;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _checkHealth() async {
    setState(() {
      _checking = true;
      _health = null;
    });
    try {
      final body =
          await AppServices.client.get(ApiConfig.health, withCookie: false);
      final detail = body['status'] ?? body['ok'];
      if (!mounted) return;
      setState(() {
        _checking = false;
        _health = detail == null ? 'Reachable' : 'Reachable · $detail';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _health = 'Failed · ${ErrorMapper.messageFor(e)}';
      });
    }
  }

  Widget _row(String label, Widget value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 96,
                child: Text(label.toUpperCase(), style: AppTypography.monoTiny)),
            Expanded(child: value),
          ],
        ),
      );

  Text _text(String s) =>
      Text(s, style: AppTypography.body.copyWith(fontSize: 11));

  @override
  Widget build(BuildContext context) {
    final s = _session;
    return AppShell(
      route: AppRoutes.settings,
      title: 'Settings',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) ...[
            ErrorBannerCard(error: _error!, onRetry: _load),
            const SizedBox(height: 12),
          ],
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  icon: Icons.cloud_outlined,
                  eyebrow: 'Connection',
                  title: 'Server',
                ),
                const SizedBox(height: 14),
                _row('Base URL', _text(ApiConfig.baseUrl)),
                if (_loading)
                  const LinearProgressIndicator(
                      minHeight: 2, color: AppColors.accentBright)
                else if (s != null) ...[
                  _row('Configured', _text(s.configured ? 'Yes' : 'No')),
                  _row(
                      'Session',
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(
                            status: s.authenticated ? 'active' : 'expired'),
                      )),
                  _row('Panel lock', _text(s.locked ? 'Locked' : 'Unlocked')),
                  if (s.locked && (s.lockReason ?? '').isNotEmpty)
                    _row('Reason', _text(s.lockReason!)),
                ],
                if (_health != null) _row('Health', _text(_health!)),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _checking ? null : _checkHealth,
                  icon: _checking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.monitor_heart_outlined, size: 16),
                  label: const Text('CHECK SERVER HEALTH'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accentBright,
                      side: const BorderSide(color: AppColors.line),
                      minimumSize: const Size.fromHeight(44)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  icon: Icons.person_outline,
                  eyebrow: 'Account',
                  title: 'Admin session',
                  detail: 'Signing out clears the stored session on this device.',
                ),
                const SizedBox(height: 14),
                NeonButton(
                  label: 'SIGN OUT',
                  icon: Icons.logout,
                  onPressed: () => AppServices.signOut(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text('XANOUAR KEYAUTH SQL · 1.0.0',
                style: AppTypography.monoTiny),
          ),
        ],
      ),
    );
  }
}
