import 'package:flutter/material.dart';
import '../app.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/clipboard_helper.dart';
import '../core/utils/validators.dart';
import '../models/project_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/neon_or_accent_button.dart';

/// Bottom sheet to edit a project, or restore/purge it from the trash.
class ProjectDetailsSheet extends StatefulWidget {
  final Project project;
  final bool inTrash;

  const ProjectDetailsSheet({
    super.key,
    required this.project,
    this.inTrash = false,
  });

  /// Resolves to true when something changed and the list should reload.
  static Future<bool?> show(BuildContext context, Project project,
      {bool inTrash = false}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfaceSolid,
      builder: (_) => ProjectDetailsSheet(project: project, inTrash: inTrash),
    );
  }

  @override
  State<ProjectDetailsSheet> createState() => _ProjectDetailsSheetState();
}

class _ProjectDetailsSheetState extends State<ProjectDetailsSheet> {
  late final TextEditingController _name;
  late final TextEditingController _announcement;
  late final TextEditingController _version;
  late final TextEditingController _url;
  late final TextEditingController _days;
  late bool _enabled;
  bool _busy = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _name = TextEditingController(text: p.name);
    _announcement = TextEditingController(text: p.announcement);
    _version = TextEditingController(text: p.latestVersion);
    _url = TextEditingController(text: p.updateUrl);
    _days = TextEditingController(text: '${p.autoExpireDays}');
    _enabled = p.enabled;
  }

  @override
  void dispose() {
    _name.dispose();
    _announcement.dispose();
    _version.dispose();
    _url.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await action();
      if (!mounted) return;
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

  Future<void> _save() async {
    final name = _name.text.trim();
    final version = _version.text.trim();
    final days = int.tryParse(_days.text.trim());
    if (name.isEmpty) return setState(() => _err = 'Project name is required.');
    if (version.isNotEmpty && !Validators.isVersion(version)) {
      return setState(() => _err = 'Version format is invalid.');
    }
    if (!Validators.isHttpsUrl(_url.text)) {
      return setState(() => _err = 'Update URL must be a valid https:// URL.');
    }
    if (days == null || days < 1) {
      return setState(() => _err = 'Auto-expire days must be a positive number.');
    }
    final p = widget.project;
    final updated = Project(
      id: p.id,
      name: name,
      publicKey: p.publicKey,
      enabled: _enabled,
      announcement: _announcement.text.trim(),
      latestVersion: version,
      updateUrl: _url.text.trim(),
      autoExpireDays: days,
      expiresAt: p.expiresAt,
      deletedAt: p.deletedAt,
      createdAt: p.createdAt,
      updatedAt: p.updatedAt,
      licenseCount: p.licenseCount,
    );
    await _run(() => AppServices.projects.updateProject(updated));
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Move to trash?',
      message: '"${widget.project.name}" will be moved to the trash.',
      confirmLabel: 'Move to trash',
      destructive: true,
    );
    if (ok) await _run(() => AppServices.projects.deleteProject(widget.project.id));
  }

  Future<void> _restore() =>
      _run(() => AppServices.projects.restoreProject(widget.project.id));

  Future<void> _purge() async {
    final ok = await confirmDialog(
      context,
      title: 'Delete permanently?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete forever',
      destructive: true,
    );
    if (ok) await _run(() => AppServices.projects.purgeProject(widget.project.id));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.inTrash ? 'TRASHED PROJECT' : 'PROJECT SETTINGS',
                style: AppTypography.monoTiny),
            const SizedBox(height: 4),
            Text(p.name, style: AppTypography.h2),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () => ClipboardHelper.copy(context, p.publicKey,
                  label: 'Project key copied'),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.bg2,
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(p.publicKey,
                          style: AppTypography.tiny.copyWith(
                              fontFamily: AppTypography.monoFamily,
                              color: AppColors.accentBright)),
                    ),
                    const Icon(Icons.copy, size: 15, color: AppColors.muted2),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (widget.inTrash) ...[
              Text(
                'This project is in the trash. Restore it to use it again, '
                'or delete it permanently.',
                style: AppTypography.tiny.copyWith(height: 1.5),
              ),
              if (_err != null) ...[
                const SizedBox(height: 10),
                Text(_err!,
                    style: AppTypography.tiny
                        .copyWith(color: AppColors.amber)),
              ],
              const SizedBox(height: 16),
              NeonButton(
                  label: 'RESTORE',
                  icon: Icons.restore,
                  loading: _busy,
                  onPressed: _restore),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _busy ? null : _purge,
                icon: const Icon(Icons.delete_forever_outlined, size: 16),
                label: const Text('DELETE PERMANENTLY'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusBanned,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size.fromHeight(44)),
              ),
            ] else ...[
              CustomTextField(
                  label: 'Name', hint: 'Project name', controller: _name),
              const SizedBox(height: 12),
              CustomTextField(
                  label: 'Announcement',
                  hint: 'Message shown to clients',
                  controller: _announcement,
                  maxLines: 2),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                        label: 'Latest version',
                        hint: '1.0.0',
                        controller: _version),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                        label: 'Auto-expire days',
                        hint: '60',
                        controller: _days,
                        keyboardType: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                  label: 'Update URL',
                  hint: 'https://…',
                  controller: _url,
                  keyboardType: TextInputType.url),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.accentBright,
                title: Text('Project enabled',
                    style: AppTypography.body.copyWith(fontSize: 12)),
                value: _enabled,
                onChanged: _busy ? null : (v) => setState(() => _enabled = v),
              ),
              if (_err != null) ...[
                Text(_err!,
                    style: AppTypography.tiny
                        .copyWith(color: AppColors.amber, height: 1.5)),
                const SizedBox(height: 10),
              ],
              NeonButton(
                  label: 'SAVE CHANGES',
                  icon: Icons.save_outlined,
                  loading: _busy,
                  onPressed: _save),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('MOVE TO TRASH'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusBanned,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size.fromHeight(44)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
