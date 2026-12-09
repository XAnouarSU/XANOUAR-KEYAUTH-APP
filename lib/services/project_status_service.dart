import '../config/api_config.dart';
import '../models/auth_models.dart';
import 'api_client.dart';

/// GET /api/project/status
class ProjectStatusService {
  final ApiClient _client;
  ProjectStatusService({required ApiClient client}) : _client = client;

  Future<ProjectStatus> fetch({String? projectKey}) async {
    final key = projectKey?.trim() ?? '';
    final body = await _client.get(
      ApiConfig.projectStatus,
      query: key.isEmpty ? null : {'projectKey': key},
      withCookie: false,
    );
    return ProjectStatus.fromJson(body);
  }
}
