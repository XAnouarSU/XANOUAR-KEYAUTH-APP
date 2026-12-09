import 'dart:async';
import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/constants/ui_constants.dart';
import '../core/errors/api_exception.dart';
import '../core/utils/date_formatter.dart';
import '../models/audit_log_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';

/// Single audit-log row, shared by the dashboard and the logs screen.
class AuditLogTile extends StatelessWidget {
  final AuditLog log;
  const AuditLogTile({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final color = log.success ? AppColors.statusActive : AppColors.statusBanned;
    final meta = [
      if (log.reason.isNotEmpty) log.reason,
      if (log.projectName != null && log.projectName!.isNotEmpty)
        log.projectName!,
      if (log.ipAddress != null && log.ipAddress!.isNotEmpty) log.ipAddress!,
      if (log.countryCode != null && log.countryCode!.isNotEmpty)
        log.countryCode!,
    ].join('  ·  ');
    return GlassPanel(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(log.success ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 17, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(log.action.toUpperCase(),
                          style: AppTypography.monoTiny
                              .copyWith(color: color, fontSize: 8)),
                    ),
                    Text(DateFormatter.relative(log.createdAt),
                        style: AppTypography.tiny),
                  ],
                ),
                const SizedBox(height: 4),
                Text(log.keyCode.isEmpty ? '—' : log.keyCode,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                        fontFamily: AppTypography.monoFamily, fontSize: 11)),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(meta,
                      style: AppTypography.tiny.copyWith(height: 1.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _loading = true;
  ApiException? _error;
  List<AuditLog> _logs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await AppServices.telemetry.getLogs(
        search: _searchCtrl.text.trim(),
        limit: UiConstants.logsLimit,
      );
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (AppServices.handleAuthError(context, e)) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.logs,
      title: 'Activity',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: CustomTextField(
              hint: 'Search key, HWID, IP, reason…',
              controller: _searchCtrl,
              onChanged: _onSearch,
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: ErrorBannerCard(error: _error!, onRetry: _load),
            ),
          Expanded(child: _list()),
        ],
      ),
    );
  }

  Widget _list() {
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          LoadingSkeletonCard(height: 76),
          SizedBox(height: 10),
          LoadingSkeletonCard(height: 76),
          SizedBox(height: 10),
          LoadingSkeletonCard(height: 76),
        ],
      );
    }
    if (_logs.isEmpty && _error == null) {
      return const EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'NO ACTIVITY',
        message: 'No authentication events match this search.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accentBright,
      backgroundColor: AppColors.surfaceSolid,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: _logs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => AuditLogTile(log: _logs[i]),
      ),
    );
  }
}
