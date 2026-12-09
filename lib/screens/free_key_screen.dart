import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Read-only view of GET /api/admin/freekeys.
/// The response is rendered generically (whatever fields the server returns),
/// so nothing is invented about its shape.
class FreeKeyScreen extends StatefulWidget {
  const FreeKeyScreen({super.key});

  @override
  State<FreeKeyScreen> createState() => _FreeKeyScreenState();
}

class _FreeKeyScreenState extends State<FreeKeyScreen> {
  bool _loading = true;
  ApiException? _error;
  Map<String, dynamic> _data = const {};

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
      final data = await AppServices.telemetry.getFreeKeyData();
      if (!mounted) return;
      setState(() {
        _data = data;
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

  static String _label(String key) => key.replaceAll('_', ' ').toUpperCase();

  static String _fmt(dynamic v) {
    if (v == null) return '—';
    if (v is bool) return v ? 'Yes' : 'No';
    return v.toString();
  }

  Widget _kv(String k, dynamic v) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(_label(k), style: AppTypography.monoTiny)),
            Expanded(
              child: Text(_fmt(v),
                  style: AppTypography.body.copyWith(fontSize: 11)),
            ),
          ],
        ),
      );

  Widget _section(String key, dynamic value) {
    if (value is Map) {
      return GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
                icon: Icons.tune, eyebrow: 'Free keys', title: _label(key)),
            const SizedBox(height: 12),
            for (final e in value.entries) _kv(e.key.toString(), e.value),
          ],
        ),
      );
    }
    if (value is List) {
      return GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              icon: Icons.list_alt,
              eyebrow: 'Free keys',
              title: _label(key),
              detail: '${value.length} item${value.length == 1 ? '' : 's'}',
            ),
            const SizedBox(height: 12),
            if (value.isEmpty)
              Text('Nothing here yet.', style: AppTypography.tiny),
            for (final item in value.take(30))
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bg2,
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: item is Map
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item['status'] != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: StatusBadge(status: item['status'].toString()),
                            ),
                          for (final e in item.entries)
                            if (e.key != 'status') _kv(e.key.toString(), e.value),
                        ],
                      )
                    : Text(_fmt(item), style: AppTypography.tiny),
              ),
            if (value.length > 30)
              Text('Showing first 30 of ${value.length}.',
                  style: AppTypography.tiny),
          ],
        ),
      );
    }
    return GlassPanel(child: _kv(key, value));
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.freeKey,
      title: 'Free Keys',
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
                LoadingSkeletonCard(height: 140),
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
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) ...[
                    ErrorBannerCard(error: _error!, onRetry: _load),
                    const SizedBox(height: 12),
                  ],
                  if (_data.isEmpty && _error == null)
                    const EmptyStateView(
                      icon: Icons.card_giftcard_outlined,
                      title: 'NO FREE-KEY DATA',
                      message: 'The server returned no free-key settings.',
                    ),
                  for (final e in _data.entries) ...[
                    _section(e.key, e.value),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
    );
  }
}
