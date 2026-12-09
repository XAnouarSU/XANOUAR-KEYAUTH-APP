import 'dart:async';
import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/constants/ui_constants.dart';
import '../core/errors/api_exception.dart';
import '../core/utils/clipboard_helper.dart';
import '../core/utils/date_formatter.dart';
import '../models/dashboard_summary_model.dart';
import '../models/key_model.dart';
import '../models/project_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';
import '../widgets/picker_field.dart';
import '../widgets/status_badge.dart';
import 'key_editor_sheet.dart';

class KeysScreen extends StatefulWidget {
  const KeysScreen({super.key});

  @override
  State<KeysScreen> createState() => _KeysScreenState();
}

class _KeysScreenState extends State<KeysScreen> {
  static const _statuses = ['all', 'active', 'expired', 'revoked', 'banned'];

  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _status = 'all';
  String? _projectId;
  int _page = 1;
  bool _loading = true;
  ApiException? _error;
  List<LicenseKey> _keys = const [];
  KeyMetrics _metrics = KeyMetrics.empty;
  Pagination _pagination =
      const Pagination(page: 1, pageSize: 20, total: 0, pageCount: 1);
  List<Project> _projects = const [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProjects() async {
    try {
      final list = await AppServices.projects.listProjects();
      if (!mounted) return;
      setState(() => _projects = list);
    } on ApiException {
      // Non-fatal: the key list reports its own errors.
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await AppServices.keys.listKeys(
        search: _searchCtrl.text.trim(),
        status: _status,
        limit: UiConstants.keysPageSize,
        page: _page,
        projectId: _projectId,
      );
      if (!mounted) return;
      setState(() {
        _keys = r.keys;
        _metrics = r.metrics;
        _pagination = r.pagination;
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

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _page = 1;
      _load();
    });
  }

  void _setStatus(String s) {
    if (s == _status) return;
    setState(() {
      _status = s;
      _page = 1;
    });
    _load();
  }

  void _goTo(int page) {
    setState(() => _page = page);
    _load();
  }

  Future<void> _create() async {
    final ok = await KeyEditorSheet.showCreate(context,
        projects: _projects, initialProjectId: _projectId);
    if (ok == true) {
      _page = 1;
      _load();
    }
  }

  Future<void> _open(LicenseKey k) async {
    final ok = await KeyEditorSheet.showActions(context, k);
    if (ok == true) _load();
  }

  String get _projectLabel {
    if (_projectId == null) return 'All projects';
    for (final p in _projects) {
      if (p.id == _projectId) return p.name;
    }
    return 'All projects';
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.keys,
      title: 'License Keys',
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('NEW KEYS'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                CustomTextField(
                  hint: 'Search key, note, HWID…',
                  controller: _searchCtrl,
                  onChanged: _onSearch,
                ),
                const SizedBox(height: 10),
                PickerField<String>(
                  valueLabel: _projectLabel,
                  options: [
                    (value: '', label: 'All projects'),
                    for (final p in _projects) (value: p.id, label: p.name),
                  ],
                  onSelected: (v) {
                    setState(() {
                      _projectId = v.isEmpty ? null : v;
                      _page = 1;
                    });
                    _load();
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statuses.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ChoiceChip(
                      label: Text(_statuses[i].toUpperCase(),
                          style: const TextStyle(fontSize: 10)),
                      selected: _status == _statuses[i],
                      onSelected: (_) => _setStatus(_statuses[i]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: ErrorBannerCard(error: _error!, onRetry: _load),
            ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          LoadingSkeletonCard(height: 96),
          SizedBox(height: 10),
          LoadingSkeletonCard(height: 96),
          SizedBox(height: 10),
          LoadingSkeletonCard(height: 96),
        ],
      );
    }
    if (_keys.isEmpty && _error == null) {
      return const EmptyStateView(
        icon: Icons.key_outlined,
        title: 'NO KEYS',
        message: 'No license keys match these filters.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accentBright,
      backgroundColor: AppColors.surfaceSolid,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              '${_metrics.total} total · ${_metrics.active} active · '
              '${_metrics.bound} bound',
              style: AppTypography.monoTiny,
            ),
          ),
          for (final k in _keys) ...[
            _KeyTile(item: k, onTap: () => _open(k)),
            const SizedBox(height: 10),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: _pagination.page > 1
                    ? () => _goTo(_pagination.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 18),
                label: const Text('PREV'),
              ),
              Text('${_pagination.page} / ${_pagination.pageCount}',
                  style: AppTypography.monoTiny),
              TextButton.icon(
                onPressed: _pagination.page < _pagination.pageCount
                    ? () => _goTo(_pagination.page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 18),
                label: const Text('NEXT'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyTile extends StatelessWidget {
  final LicenseKey item;
  final VoidCallback onTap;
  const _KeyTile({required this.item, required this.onTap});

  Widget _meta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.muted2),
          const SizedBox(width: 4),
          Flexible(
            child: Text(text,
                overflow: TextOverflow.ellipsis, style: AppTypography.tiny),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final k = item;
    final hwid = (k.hwid == null || k.hwid!.isEmpty) ? 'Unbound' : k.hwid!;
    return GlassPanel(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(k.keyCode,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                        fontFamily: AppTypography.monoFamily, fontSize: 12)),
              ),
              StatusBadge(status: k.status),
              IconButton(
                visualDensity: VisualDensity.compact,
                iconSize: 15,
                icon: const Icon(Icons.copy, color: AppColors.muted2),
                onPressed: () =>
                    ClipboardHelper.copy(context, k.keyCode, label: 'Key copied'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _meta(Icons.folder_outlined, k.projectName ?? '—'),
              _meta(Icons.schedule, DateFormatter.expiry(k.expiresAt)),
              _meta(Icons.smartphone_outlined, hwid),
            ],
          ),
          if (k.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(k.note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.tiny.copyWith(height: 1.5)),
          ],
        ],
      ),
    );
  }
}
