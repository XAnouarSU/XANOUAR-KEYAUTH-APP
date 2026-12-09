import 'package:flutter/material.dart';
import '../app.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/license_messages.dart';
import '../models/auth_models.dart';
import '../services/device_prefs.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'custom_text_field.dart';
import 'glass_panel.dart';
import 'neon_or_accent_button.dart';
import 'section_header.dart';

/// License key + HWID verification against POST /api/x77-auth.
class LicenseVerifyCard extends StatefulWidget {
  /// Called with the project key whenever it is committed (verify / submit).
  final ValueChanged<String> onProjectKeyCommitted;

  const LicenseVerifyCard({super.key, required this.onProjectKeyCommitted});

  @override
  State<LicenseVerifyCard> createState() => _LicenseVerifyCardState();
}

class _LicenseVerifyCardState extends State<LicenseVerifyCard> {
  final _prefs = DevicePrefs();
  final _project = TextEditingController();
  final _key = TextEditingController();
  final _hwid = TextEditingController();
  bool _loading = false;
  VerifyResult? _result;
  ApiException? _error;
  String? _inputError;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = await _prefs.load();
    if (!mounted) return;
    _hwid.text = saved.hwid;
    _project.text = saved.projectKey;
    if (saved.projectKey.isNotEmpty) {
      widget.onProjectKeyCommitted(saved.projectKey);
    }
  }

  @override
  void dispose() {
    _project.dispose();
    _key.dispose();
    _hwid.dispose();
    super.dispose();
  }

  Future<void> _useInstallId() async {
    final id = await _prefs.getOrCreateInstallId();
    if (!mounted) return;
    setState(() => _hwid.text = id);
  }

  Future<void> _verify() async {
    final key = _key.text.trim();
    final hwid = _hwid.text.trim();
    final project = _project.text.trim();
    if (key.isEmpty || hwid.isEmpty) {
      setState(() {
        _result = null;
        _error = null;
        _inputError = key.isEmpty
            ? 'Enter a license key.'
            : 'Enter an HWID (or tap USE INSTALL ID).';
      });
      return;
    }
    setState(() {
      _loading = true;
      _result = null;
      _error = null;
      _inputError = null;
    });
    await _prefs.save(hwid: hwid, projectKey: project);
    widget.onProjectKeyCommitted(project);
    try {
      final r = await AppServices.license
          .verify(key: key, hwid: hwid, projectKey: project);
      if (!mounted) return;
      setState(() {
        _result = r;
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

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: Icons.verified_user_outlined,
            eyebrow: 'License',
            title: 'Verify license & HWID',
            detail: 'Checks your key against this device ID.',
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Project key (optional)',
            hint: 'XKS_…',
            controller: _project,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'License key',
            hint: 'XKS-XXXX-XXXX',
            controller: _key,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'HWID',
            hint: 'Device identifier',
            controller: _hwid,
            suffix: TextButton(
              onPressed: _useInstallId,
              child: const Text('USE INSTALL ID',
                  style: TextStyle(fontSize: 9)),
            ),
          ),
          if (_inputError != null) ...[
            const SizedBox(height: 10),
            Text(_inputError!,
                style: AppTypography.tiny
                    .copyWith(color: AppColors.crimsonSoft, height: 1.5)),
          ],
          const SizedBox(height: 14),
          NeonButton(
            label: 'VERIFY LICENSE',
            icon: Icons.shield_outlined,
            loading: _loading,
            onPressed: _verify,
          ),
          if (_result != null) ...[
            const SizedBox(height: 14),
            _resultPanel(_result!),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            _banner(
              AppColors.amber,
              Icons.cloud_off_outlined,
              _error!.type == ApiErrorType.network ? 'NETWORK' : 'ERROR',
              ErrorMapper.messageFor(_error!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultPanel(VerifyResult r) {
    if (r.valid) {
      final date = r.expiryDate;
      String expiryText;
      if (r.isLifetime) {
        expiryText = 'Lifetime license';
      } else if (date != null) {
        expiryText =
            'Expires ${DateFormatter.short(date.toLocal())} · ${DateFormatter.expiry(date.toUtc().toIso8601String())} left';
      } else {
        expiryText = 'Expiry: ${r.expiry}';
      }
      return _banner(AppColors.statusActive, Icons.check_circle_outline,
          'LICENSE VALID', expiryText);
    }
    final m = LicenseMessages.describe(r);
    return _banner(AppColors.crimson, Icons.gpp_bad_outlined, m.title, m.detail);
  }

  Widget _banner(Color color, IconData icon, String title, String detail) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTypography.monoTiny
                          .copyWith(color: color, fontSize: 9)),
                  const SizedBox(height: 4),
                  Text(detail,
                      style: AppTypography.body
                          .copyWith(fontSize: 11, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}
