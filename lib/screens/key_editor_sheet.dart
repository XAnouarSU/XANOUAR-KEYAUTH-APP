import 'package:flutter/material.dart';
import '../app.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/clipboard_helper.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/validators.dart';
import '../models/key_model.dart';
import '../models/project_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/neon_or_accent_button.dart';
import '../widgets/picker_field.dart';
import '../widgets/status_badge.dart';

/// Entry points for the license-key bottom sheets.
class KeyEditorSheet {
  KeyEditorSheet._();

  /// Create one or more keys. Resolves true if keys were created.
  static Future<bool?> showCreate(
    BuildContext context, {
    required List<Project> projects,
    String? initialProjectId,
  }) =>
      _show(context,
          _CreateKeysSheet(projects: projects, initialProjectId: initialProjectId));

  /// Manage an existing key. Resolves true if it was changed.
  static Future<bool?> showActions(BuildContext context, LicenseKey key) =>
      _show(context, _KeyActionsSheet(item: key));

  static Future<bool?> _show(BuildContext context, Widget child) =>
      showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.surfaceSolid,
        builder: (_) => child,
      );
}

class _SheetFrame extends StatelessWidget {
  final String eyebrow;
  final String title;
  final List<Widget> children;
  const _SheetFrame(
      {required this.eyebrow, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(eyebrow.toUpperCase(), style: AppTypography.monoTiny),
            const SizedBox(height: 4),
            Text(title, style: AppTypography.h2),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────── Create keys ───────────────────────────────

class _CreateKeysSheet extends StatefulWidget {
  final List<Project> projects;
  final String? initialProjectId;
  const _CreateKeysSheet({required this.projects, this.initialProjectId});

  @override
  State<_CreateKeysSheet> createState() => _CreateKeysSheetState();
}

class _CreateKeysSheetState extends State<_CreateKeysSheet> {
  final _count = TextEditingController(text: '1');
  final _prefix = TextEditingController(text: 'XKS');
  final _days = TextEditingController(text: '30');
  final _note = TextEditingController();
  final _custom = TextEditingController();
  String? _projectId;
  bool _lifetime = false;
  bool _busy = false;
  String? _err;
  List<LicenseKey>? _created;

  @override
  void initState() {
    super.initState();
    _projectId = widget.initialProjectId ??
        (widget.projects.isNotEmpty ? widget.projects.first.id : null);
  }

  @override
  void dispose() {
    _count.dispose();
    _prefix.dispose();
    _days.dispose();
    _note.dispose();
    _custom.dispose();
    super.dispose();
  }

  String get _projectName {
    for (final p in widget.projects) {
      if (p.id == _projectId) return p.name;
    }
    return 'Select a project';
  }

  Future<void> _submit() async {
    final pid = _projectId;
    final custom = _custom.text.trim().toUpperCase();
    final count = custom.isNotEmpty ? 1 : int.tryParse(_count.text.trim());
    final days = _lifetime ? null : int.tryParse(_days.text.trim());
    final prefix = _prefix.text.trim().isEmpty
        ? 'XKS'
        : _prefix.text.trim().toUpperCase();

    if (pid == null) return setState(() => _err = 'Select a project.');
    if (count == null || count < 1) {
      return setState(() => _err = 'Quantity must be at least 1.');
    }
    if (custom.isNotEmpty && !Validators.isCustomKey(custom)) {
      return setState(() => _err =
          'Custom key must be 6-128 chars: A-Z, 0-9, _ or -.');
    }
    if (!_lifetime && (days == null || days < 1)) {
      return setState(() => _err = 'Duration must be at least 1 day.');
    }

    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final keys = await AppServices.keys.createKeys(
        projectId: pid,
        count: count,
        prefix: prefix,
        days: days,
        lifetime: _lifetime,
        note: _note.text.trim(),
        customKey: custom.isEmpty ? null : custom,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _created = keys;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (AppServices.handleAuthError(context, e)) return;
      setState(() {
        _busy = false;
        _err = ErrorMapper.messageFor(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final created = _created;
    if (created != null) {
      final codes = created.map((k) => k.keyCode).join('\n');
      return _SheetFrame(
        eyebrow: 'Success',
        title: '${created.length} key${created.length == 1 ? '' : 's'} created',
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bg2,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SelectableText(codes,
                style: AppTypography.body.copyWith(
                    fontFamily: AppTypography.monoFamily,
                    fontSize: 12,
                    height: 1.7,
                    color: AppColors.accentBright)),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => ClipboardHelper.copy(context, codes,
                label: 'Keys copied'),
            icon: const Icon(Icons.copy, size: 15),
            label: const Text('COPY ALL'),
            style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accentBright,
                side: const BorderSide(color: AppColors.line),
                minimumSize: const Size.fromHeight(44)),
          ),
          const SizedBox(height: 10),
          NeonButton(
              label: 'DONE',
              onPressed: () => Navigator.of(context).pop(true)),
        ],
      );
    }

    if (widget.projects.isEmpty) {
      return _SheetFrame(
        eyebrow: 'New keys',
        title: 'No project available',
        children: [
          Text('Create a project first, then generate keys for it.',
              style: AppTypography.tiny.copyWith(height: 1.5)),
        ],
      );
    }

    final hasCustom = _custom.text.trim().isNotEmpty;
    return _SheetFrame(
      eyebrow: 'New keys',
      title: 'Generate license keys',
      children: [
        PickerField<String>(
          label: 'Project',
          valueLabel: _projectName,
          options: [for (final p in widget.projects) (value: p.id, label: p.name)],
          onSelected: (v) => setState(() => _projectId = v),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                  label: 'Quantity',
                  hint: '1',
                  controller: _count,
                  keyboardType: TextInputType.number),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                  label: 'Prefix', hint: 'XKS', controller: _prefix),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.accentBright,
          title: Text('Lifetime key',
              style: AppTypography.body.copyWith(fontSize: 12)),
          value: _lifetime,
          onChanged: (v) => setState(() => _lifetime = v),
        ),
        if (!_lifetime) ...[
          CustomTextField(
              label: 'Duration (days)',
              hint: '30',
              controller: _days,
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
        ],
        CustomTextField(
            label: 'Custom key (optional, creates 1 key)',
            hint: 'MY-CUSTOM-KEY',
            controller: _custom,
            onChanged: (_) => setState(() {})),
        if (hasCustom)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Quantity is ignored when a custom key is set.',
                style: AppTypography.tiny),
          ),
        const SizedBox(height: 12),
        CustomTextField(label: 'Note', hint: 'Optional note', controller: _note),
        if (_err != null) ...[
          const SizedBox(height: 10),
          Text(_err!,
              style: AppTypography.tiny
                  .copyWith(color: AppColors.amber, height: 1.5)),
        ],
        const SizedBox(height: 16),
        NeonButton(
            label: 'GENERATE',
            icon: Icons.vpn_key_outlined,
            loading: _busy,
            onPressed: _submit),
      ],
    );
  }
}

// ─────────────────────────────── Key actions ───────────────────────────────

class _KeyActionsSheet extends StatefulWidget {
  final LicenseKey item;
  const _KeyActionsSheet({required this.item});

  @override
  State<_KeyActionsSheet> createState() => _KeyActionsSheetState();
}

class _KeyActionsSheetState extends State<_KeyActionsSheet> {
  final _extendDays = TextEditingController(text: '30');
  late String _newStatus;
  bool _busy = false;
  String? _err;

  static const _statuses = ['active', 'expired', 'revoked', 'banned'];

  @override
  void initState() {
    super.initState();
    _newStatus = _statuses.contains(widget.item.status)
        ? widget.item.status
        : 'active';
  }

  @override
  void dispose() {
    _extendDays.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String> Function() action) async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final msg = await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (AppServices.handleAuthError(context, e)) return;
      setState(() {
        _busy = false;
        _err = ErrorMapper.messageFor(e);
      });
    }
  }

  Future<void> _extend() {
    final days = int.tryParse(_extendDays.text.trim());
    if (days == null || days < 1) {
      setState(() => _err = 'Days must be at least 1.');
      return Future.value();
    }
    return _run(() => AppServices.keys.extendKey(widget.item.keyCode, days));
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Delete key?',
      message: '${widget.item.keyCode} will be removed permanently.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (ok) await _run(() => AppServices.keys.deleteKey(widget.item.keyCode));
  }

  Widget _row(String label, String value, {bool mono = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 84,
                child: Text(label.toUpperCase(), style: AppTypography.monoTiny)),
            Expanded(
              child: Text(value,
                  style: AppTypography.body.copyWith(
                      fontSize: 11,
                      fontFamily: mono ? AppTypography.monoFamily : null)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final k = widget.item;
    return _SheetFrame(
      eyebrow: 'License key',
      title: 'Manage key',
      children: [
        Row(
          children: [
            Expanded(
              child: Text(k.keyCode,
                  style: AppTypography.body.copyWith(
                      fontFamily: AppTypography.monoFamily,
                      fontSize: 13,
                      color: AppColors.accentBright)),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 16, color: AppColors.muted2),
              onPressed: () => ClipboardHelper.copy(context, k.keyCode,
                  label: 'Key copied'),
            ),
            StatusBadge(status: k.status),
          ],
        ),
        const SizedBox(height: 10),
        _row('Project', k.projectName ?? '—'),
        _row('Expires', DateFormatter.expiry(k.expiresAt)),
        _row('HWID', k.hwid == null || k.hwid!.isEmpty ? 'Unbound' : k.hwid!,
            mono: true),
        _row('Devices', 'max ${k.maxDevices}'),
        _row('Last IP', k.lastIp ?? '—'),
        _row('Last seen', DateFormatter.relative(k.lastSeenAt)),
        if (k.note.isNotEmpty) _row('Note', k.note),
        const Divider(color: AppColors.line, height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CustomTextField(
                  label: 'Extend by (days)',
                  hint: '30',
                  controller: _extendDays,
                  keyboardType: TextInputType.number),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 110,
              child: NeonButton(
                  label: 'EXTEND',
                  onPressed: _busy ? null : _extend),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: PickerField<String>(
                label: 'Set status',
                valueLabel: _newStatus.toUpperCase(),
                options: [for (final s in _statuses) (value: s, label: s.toUpperCase())],
                onSelected: (v) => setState(() => _newStatus = v),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 110,
              child: NeonButton(
                  label: 'APPLY',
                  onPressed: _busy
                      ? null
                      : () => _run(() =>
                          AppServices.keys.setStatus(k.keyCode, _newStatus))),
            ),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => _run(() => AppServices.keys.resetHwid(k.keyCode)),
          icon: const Icon(Icons.restart_alt, size: 16),
          label: const Text('RESET HWID'),
          style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accentBright,
              side: const BorderSide(color: AppColors.line),
              minimumSize: const Size.fromHeight(44)),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () => _run(() => AppServices.keys.toggleStatus(k.keyCode)),
          icon: const Icon(Icons.toggle_on_outlined, size: 18),
          label: const Text('TOGGLE STATUS'),
          style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accentBright,
              side: const BorderSide(color: AppColors.line),
              minimumSize: const Size.fromHeight(44)),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy ? null : _delete,
          icon: const Icon(Icons.delete_outline, size: 16),
          label: const Text('DELETE KEY'),
          style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusBanned,
              side: const BorderSide(color: AppColors.line),
              minimumSize: const Size.fromHeight(44)),
        ),
        if (_err != null) ...[
          const SizedBox(height: 10),
          Text(_err!,
              style: AppTypography.tiny
                  .copyWith(color: AppColors.amber, height: 1.5)),
        ],
        if (_busy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(
              minHeight: 2, color: AppColors.accentBright),
        ],
      ],
    );
  }
}
