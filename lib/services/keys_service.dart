import '../config/api_config.dart';
import '../models/dashboard_summary_model.dart';
import '../models/key_model.dart';
import 'api_client.dart';

class KeysService {
  final ApiClient _client;
  KeysService({required ApiClient client}) : _client = client;

  /// GET /api/admin/keys?search=&status=&limit=&page=&projectId=
  Future<({List<LicenseKey> keys, KeyMetrics metrics, Pagination pagination})>
      listKeys({
    String search = '',
    String status = 'all',
    int limit = 20,
    int page = 1,
    String? projectId,
  }) async {
    final body = await _client.get(ApiConfig.adminKeys, query: {
      if (search.isNotEmpty) 'search': search,
      'status': status,
      'limit': '$limit',
      'page': '$page',
      if (projectId != null) 'projectId': projectId,
    });
    final keys = (body['keys'] as List<dynamic>? ?? [])
        .map((e) => LicenseKey.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      keys: keys,
      metrics:
          KeyMetrics.fromJson(body['metrics'] as Map<String, dynamic>? ?? {}),
      pagination: Pagination.fromJson(
          body['pagination'] as Map<String, dynamic>? ?? {}),
    );
  }

  /// POST /api/admin/keys
  Future<List<LicenseKey>> createKeys({
    required String projectId,
    required int count,
    String prefix = 'XKS',
    int? days,
    bool lifetime = false,
    String note = '',
    String? customKey,
  }) async {
    final body = await _client.post(ApiConfig.adminKeys, {
      'projectId': projectId,
      'count': count,
      'prefix': prefix,
      if (lifetime) 'lifetime': true else 'days': days ?? 30,
      'note': note,
      if (customKey != null) 'customKey': customKey,
    });
    return (body['keys'] as List<dynamic>? ?? [])
        .map((e) => LicenseKey.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// PATCH /api/admin/keys - extend / reset_hwid / toggle_status / set_status / delete
  Future<String> extendKey(String keyCode, int days) =>
      _action(keyCode, 'extend', extra: {'days': days});

  Future<String> resetHwid(String keyCode) => _action(keyCode, 'reset_hwid');

  Future<String> toggleStatus(String keyCode) =>
      _action(keyCode, 'toggle_status');

  Future<String> setStatus(String keyCode, String status) =>
      _action(keyCode, 'set_status', extra: {'status': status});

  Future<String> deleteKey(String keyCode) => _action(keyCode, 'delete');

  Future<String> _action(String keyCode, String action,
      {Map<String, dynamic>? extra}) async {
    final body = await _client.patch(ApiConfig.adminKeys, {
      'keyCode': keyCode,
      'action': action,
      ...?extra,
    });
    return body['message'] as String? ?? 'Done.';
  }
}
