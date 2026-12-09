import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/clipboard_helper.dart';
import '../models/project_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_banner_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/loading_skeleton_card.dart';
import '../widgets/neon_or_accent_button.dart';
import 'project_details_sheet.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  bool _trash = false;
  bool _loading = true;
  ApiException? _error;
  List<Project> _projects = const [];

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
      final list = await AppServices.projects.listProjects(trash: _trash);
      if (!mounted) return;
      setState(() {
        _projects = list;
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

  Future<void> _open(Project p) async {
    final changed =
        await ProjectDetailsSheet.show(context, p, inTrash: _trash);
    if (changed == true) _load();
  }

  Future<void> _create() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfaceSolid,
      builder: (_) => const _CreateProjectSheet(),
    );
    if (created == true) _load();
  }

  void _setTrash(bool v) {
    if (_trash == v) return;
    setState(() => _trash = v);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      route: AppRoutes.projects,
      title: 'Projects',
      floatingActionButton: _trash
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('NEW PROJECT'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Projects'),
                  selected: !_trash,
                  onSelected: (_) => _setTrash(false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Trash'),
                  selected: _trash,
                  onSelected: (_) => _setTrash(true),
                ),
              ],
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
          LoadingSkeletonCard(height: 120),
          SizedBox(height: 12),
          LoadingSkeletonCard(height: 120),
        ],
      );
    }
    if (_projects.isEmpty && _error == null) {
      return EmptyStateView(
        icon: _trash ? Icons.delete_outline : Icons.folder_outlined,
        title: _trash ? 'TRASH IS EMPTY' : 'NO PROJECTS',
        message: _trash
            ? 'Deleted projects appear here.'
            : 'Create your first project to start issuing keys.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accentBright,
      backgroundColor: AppColors.surfaceSolid,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: _projects.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _ProjectCard(
          project: _projects[i],
          onTap: () => _open(_projects[i]),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onTap;
  const _ProjectCard({required this.project, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = project;
    final pillColor = p.enabled ? AppColors.statusActive : AppColors.statusExpired;
    return GlassPanel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w800)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: pillColor.withOpacity(0.08),
                  border: Border.all(color: pillColor.withOpacity(0.25)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(p.enabled ? 'ENABLED' : 'DISABLED',
                    style: AppTypography.monoTiny
                        .copyWith(color: pillColor, fontSize: 7)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(p.publicKey,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.tiny.copyWith(
                        fontFamily: AppTypography.monoFamily,
                        color: AppColors.accentBright)),
              ),
              InkWell(
                onTap: () => ClipboardHelper.copy(context, p.publicKey,
                    label: 'Project key copied'),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.copy, size: 14, color: AppColors.muted2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              Text('${p.licenseCount} keys', style: AppTypography.tiny),
              if (p.latestVersion.isNotEmpty)
                Text('v${p.latestVersion}', style: AppTypography.tiny),
              Text('${p.autoExpireDays}d default', style: AppTypography.tiny),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreateProjectSheet extends StatefulWidget {
  const _CreateProjectSheet();

  @override
  State<_CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<_CreateProjectSheet> {
  final _name = TextEditingController();
  final _days = TextEditingController(text: '60');
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final days = int.tryParse(_days.text.trim());
    if (name.isEmpty) return setState(() => _err = 'Project name is required.');
    if (days == null || days < 1) {
      return setState(() => _err = 'Auto-expire days must be a positive number.');
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppServices.projects.createProject(name, days);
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
            Text('NEW PROJECT', style: AppTypography.monoTiny),
            const SizedBox(height: 4),
            Text('Create project', style: AppTypography.h2),
            const SizedBox(height: 16),
            CustomTextField(
                label: 'Name', hint: 'My application', controller: _name),
            const SizedBox(height: 12),
            CustomTextField(
                label: 'Auto-expire days',
                hint: '60',
                controller: _days,
                keyboardType: TextInputType.number),
            if (_err != null) ...[
              const SizedBox(height: 10),
              Text(_err!,
                  style: AppTypography.tiny
                      .copyWith(color: AppColors.amber, height: 1.5)),
            ],
            const SizedBox(height: 16),
            NeonButton(
                label: 'CREATE',
                icon: Icons.add,
                loading: _busy,
                onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
