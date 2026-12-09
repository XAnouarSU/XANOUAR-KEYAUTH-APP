import '../config/api_config.dart';
import '../models/project_model.dart';
import 'api_client.dart';

class ProjectsService {
  final ApiClient _client;
  ProjectsService({required ApiClient client}) : _client = client;

  /// GET /api/admin/projects (?trash=true for deleted)
  Future<List<Project>> listProjects({bool trash = false}) async {
    final body = await _client.get(
      ApiConfig.adminProjects,
      query: trash ? {'trash': 'true'} : null,
    );
    final list = body['projects'] as List<dynamic>? ?? [];
    return list.map((e) => Project.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /api/admin/projects
  Future<Project> createProject(String name, int autoExpireDays) async {
    final body = await _client.post(ApiConfig.adminProjects, {
      'name': name,
      'autoExpireDays': autoExpireDays,
    });
    return Project.fromJson(body['project'] as Map<String, dynamic>);
  }

  /// PATCH /api/admin/projects - update settings
  Future<Project> updateProject(Project project) async {
    final body =
        await _client.patch(ApiConfig.adminProjects, project.toUpdateJson());
    return Project.fromJson(body['project'] as Map<String, dynamic>);
  }

  Future<String> deleteProject(String projectId) async {
    final body = await _client.patch(
        ApiConfig.adminProjects, {'projectId': projectId, 'action': 'delete'});
    return body['message'] as String? ?? 'Project moved to trash.';
  }

  Future<Project> restoreProject(String projectId) async {
    final body = await _client.patch(
        ApiConfig.adminProjects, {'projectId': projectId, 'action': 'restore'});
    return Project.fromJson(body['project'] as Map<String, dynamic>);
  }

  Future<String> purgeProject(String projectId) async {
    final body = await _client.patch(
        ApiConfig.adminProjects, {'projectId': projectId, 'action': 'purge'});
    return body['message'] as String? ?? 'Project permanently deleted.';
  }
}
