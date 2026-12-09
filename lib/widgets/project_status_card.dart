import 'package:flutter/material.dart';
import '../app.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../models/auth_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'glass_panel.dart';

enum _Phase { loading, offline, needsKey, error, disabled, active }

/// Live project status banner backed by GET /api/project/status.
class ProjectStatusCard extends StatefulWidget {
  final String projectKey;
  final int refreshTick;

  const ProjectStatusCard({
    super.key,
    required this.projectKey,
    this.refreshTick = 0,
  });

  @override
  State<ProjectStatusCard> createState() => _ProjectStatusCardState();
}

class _ProjectStatusCardState extends State<ProjectStatusCard> {
  _Phase _phase = _Phase.loading;
  ProjectStatus? _status;
  String _errorText = '';
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ProjectStatusCard old) {
    super.didUpdateWidget(old);
    if (old.projectKey != widget.projectKey ||
        old.refreshTick != widget.refreshTick) {
      _load();
    }
  }

  Future<void> _load() async {
    final seq = ++_seq;
    setState(() => _phase = _Phase.loading);
    try {
      final s = await AppServices.projectStatus
          .fetch(projectKey: widget.projectKey);
      if (!mounted || seq != _seq) return;
      setState(() {
        _status = s;
        _phase = s.enabled ? _Phase.active : _Phase.disabled;
      });
    } on ApiException catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _errorText = ErrorMapper.messageFor(e);
        _phase = switch (e.type) {
          ApiErrorType.network => _Phase.offline,
          ApiErrorType.invalidProject ||
          ApiErrorType.projectNotFound =>
            _Phase.needsKey,
          _ => _Phase.error,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    final (color, icon, title, detail) = switch (_phase) {
      _Phase.loading => (
          AppColors.accentBright,
          Icons.sync,
          'CHECKING PROJECT',
          'Contacting the server…'
        ),
      _Phase.offline => (
          AppColors.amber,
          Icons.cloud_off_outlined,
          'OFFLINE',
          _errorText
        ),
      _Phase.needsKey => (
          AppColors.amber,
          Icons.vpn_key_outlined,
          'PROJECT KEY NEEDED',
          'Enter a valid project key below to see its live status.'
        ),
      _Phase.error => (
          AppColors.crimson,
          Icons.error_outline,
          'STATUS UNAVAILABLE',
          _errorText
        ),
      _Phase.disabled => (
          AppColors.crimson,
          Icons.construction_outlined,
          'DISABLED / MAINTENANCE',
          (s?.message.isNotEmpty ?? false)
              ? s!.message
              : 'This project is currently disabled.'
        ),
      _Phase.active => (
          AppColors.statusActive,
          Icons.check_circle_outline,
          'PROJECT ACTIVE',
          (s?.message.isNotEmpty ?? false)
              ? s!.message
              : 'All systems operational.'
        ),
    };

    return GlassPanel(
      borderColor: color.withOpacity(0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _phase == _Phase.loading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: color))
                  : Icon(icon, size: 18, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: AppTypography.monoTiny
                        .copyWith(color: color, fontSize: 9)),
              ),
              if (_phase != _Phase.loading)
                InkWell(
                  onTap: _load,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.refresh,
                        size: 16, color: AppColors.muted2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(detail,
              style: AppTypography.body
                  .copyWith(fontSize: 11, height: 1.5, color: AppColors.text)),
          if (_phase == _Phase.active || _phase == _Phase.disabled) ...[
            if (s != null && s.latestVersion.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  _chip('v${s.latestVersion}'),
                  if (s.updateUrl.isNotEmpty)
                    ActionChip(
                      label: const Text('UPDATE',
                          style: TextStyle(fontSize: 9)),
                      avatar: const Icon(Icons.download, size: 13),
                      onPressed: () =>
                          AppServices.externalAuth.openUrl(s.updateUrl),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.bg2,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text,
            style: AppTypography.monoTiny
                .copyWith(color: AppColors.text, fontSize: 8)),
      );
}
