import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../models/audit_log_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/device_model.dart';
import '../models/key_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import 'logs_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  ApiException? _error;
  KeyMetrics _metrics = KeyMetrics.empty;
  List<CountryStat> _countries = const [];
  List<AuditLog> _logs = const [];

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
      final r = await Future.wait<Object>([
        AppServices.keys.listKeys(limit: 1),
        AppServices.telemetry.getDevices(),
        AppServices.telemetry.getLogs(limit: 8),
      ]);
      final keysRes = r[0]
          as ({List<LicenseKey> keys, KeyMetrics metrics, Pagination pagination});
      final devRes =
          r[1] as ({List<Device> devices, List<CountryStat> countries});
      final logs = r[2] as List<AuditLog>;
      if (!mounted) return;
      setState(() {
        _metrics = keysRes.metrics;
        _countries = devRes.countries;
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

  String _pct(int n) => _metrics.total == 0
      ? '0% of total'
      : '${(n * 100 / _metrics.total).round()}% of total';

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.dashboard,
      title: 'Overview',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, size: 20),
          onPressed: _loading ? null : _load,
        ),
      ],
      body: _loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                LoadingSkeletonCard(height: 138),
                SizedBox(height: 12),
                LoadingSkeletonCard(height: 138),
                SizedBox(height: 12),
                LoadingSkeletonCard(height: 180),
              ],
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.accentBright,
              backgroundColor: AppColors.surfaceSolid,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Text('CONTROL PANEL', style: AppTypography.monoTiny),
                  const SizedBox(height: 4),
                  Text('Overview', style: AppTypography.h1),
                  const SizedBox(height: 14),
                  if (_error != null) ...[
                    ErrorBannerCard(error: _error!, onRetry: _load),
                    const SizedBox(height: 14),
                  ],
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 148,
                    ),
                    children: [
                      StatCard(
                        icon: Icons.key_outlined,
                        label: 'Total keys',
                        value: '${_metrics.total}',
                        footnote: 'All projects',
                      ),
                      StatCard(
                        icon: Icons.check_circle_outline,
                        label: 'Active',
                        value: '${_metrics.active}',
                        footnote: _pct(_metrics.active),
                        accentColor: AppColors.green,
                      ),
                      StatCard(
                        icon: Icons.smartphone_outlined,
                        label: 'Bound HWIDs',
                        value: '${_metrics.bound}',
                        footnote: _pct(_metrics.bound),
                        accentColor: AppColors.blue,
                      ),
                      StatCard(
                        icon: Icons.schedule,
                        label: 'Expired',
                        value: '${_metrics.expired}',
                        footnote: _pct(_metrics.expired),
                        accentColor: AppColors.amber,
                      ),
                      StatCard(
                        icon: Icons.block,
                        label: 'Revoked',
                        value: '${_metrics.revoked}',
                        footnote: _pct(_metrics.revoked),
                      ),
                      StatCard(
                        icon: Icons.gpp_bad_outlined,
                        label: 'Banned',
                        value: '${_metrics.banned}',
                        footnote: _pct(_metrics.banned),
                        accentColor: AppColors.statusBanned,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _countryPanel(),
                  const SizedBox(height: 16),
                  const SectionHeader(
                    icon: Icons.bolt_outlined,
                    eyebrow: 'Live',
                    title: 'Recent activity',
                    detail: 'Latest authentication events',
                  ),
                  const SizedBox(height: 12),
                  if (_logs.isEmpty)
                    const GlassPanel(
                      child: EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'NO ACTIVITY',
                        message: 'Events appear here after the first request.',
                      ),
                    )
                  else
                    for (final log in _logs) ...[
                      AuditLogTile(log: log),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
    );
  }

  Widget _countryPanel() {
    final top = _countries.take(6).toList();
    final maxReq =
        top.fold<int>(1, (m, c) => c.requests > m ? c.requests : m);
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: Icons.public,
            eyebrow: 'Geography',
            title: 'Top countries',
            detail: 'Requests by country',
          ),
          const SizedBox(height: 14),
          if (top.isEmpty)
            Text('No country data yet.', style: AppTypography.tiny)
          else
            for (final c in top)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(c.countryCode.isEmpty ? '??' : c.countryCode,
                            style: AppTypography.body
                                .copyWith(fontSize: 11, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text('${c.requests} req · ${c.keysSeen} keys',
                            style: AppTypography.tiny),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: c.requests / maxReq,
                        minHeight: 4,
                        backgroundColor: const Color(0xFF1E293B),
                        valueColor: const AlwaysStoppedAnimation(
                            AppColors.accentBright),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
