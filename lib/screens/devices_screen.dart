import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../core/utils/clipboard_helper.dart';
import '../core/utils/date_formatter.dart';
import '../models/device_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  ApiException? _error;
  List<Device> _devices = const [];
  List<CountryStat> _countries = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await AppServices.telemetry.getDevices();
      if (!mounted) return;
      setState(() {
        _devices = r.devices;
        _countries = r.countries;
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

  List<Device> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _devices;
    return _devices.where((d) {
      return d.keyCode.toLowerCase().contains(q) ||
          d.hwid.toLowerCase().contains(q) ||
          (d.lastIp ?? '').toLowerCase().contains(q) ||
          (d.projectName ?? '').toLowerCase().contains(q) ||
          (d.countryCode ?? '').toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.devices,
      title: 'Devices & HWIDs',
      body: _loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                LoadingSkeletonCard(height: 90),
                SizedBox(height: 10),
                LoadingSkeletonCard(height: 110),
                SizedBox(height: 10),
                LoadingSkeletonCard(height: 110),
              ],
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.accentBright,
              backgroundColor: AppColors.surfaceSolid,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  if (_error != null) ...[
                    ErrorBannerCard(error: _error!, onRetry: _load),
                    const SizedBox(height: 12),
                  ],
                  if (_countries.isNotEmpty) ...[
                    GlassPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            icon: Icons.public,
                            eyebrow: 'Geography',
                            title: 'Countries',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final c in _countries)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.bg2,
                                    border: Border.all(color: AppColors.line),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${c.countryCode.isEmpty ? '??' : c.countryCode} · ${c.requests} req',
                                    style: AppTypography.tiny
                                        .copyWith(color: AppColors.text),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CustomTextField(
                    hint: 'Search key, HWID, IP, project…',
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  if (_filtered.isEmpty && _error == null)
                    const EmptyStateView(
                      icon: Icons.smartphone_outlined,
                      title: 'NO DEVICES',
                      message: 'No bound devices match this search.',
                    )
                  else
                    for (final d in _filtered) ...[
                      _DeviceTile(device: d),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final Device device;
  const _DeviceTile({required this.device});

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (device.projectName != null && device.projectName!.isNotEmpty)
        device.projectName!,
      if (device.lastIp != null && device.lastIp!.isNotEmpty) device.lastIp!,
      if (device.countryCode != null && device.countryCode!.isNotEmpty)
        device.countryCode!,
      DateFormatter.relative(device.lastSeenAt),
    ].join('  ·  ');
    return GlassPanel(
      onTap: device.hwid.isEmpty
          ? null
          : () => ClipboardHelper.copy(context, device.hwid,
              label: 'HWID copied'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(device.keyCode,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                        fontFamily: AppTypography.monoFamily, fontSize: 12)),
              ),
              StatusBadge(status: device.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(device.hwid.isEmpty ? 'Unbound' : device.hwid,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.tiny.copyWith(
                  fontFamily: AppTypography.monoFamily,
                  color: AppColors.accentBright)),
          const SizedBox(height: 6),
          Text(meta, style: AppTypography.tiny.copyWith(height: 1.5)),
        ],
      ),
    );
  }
}
