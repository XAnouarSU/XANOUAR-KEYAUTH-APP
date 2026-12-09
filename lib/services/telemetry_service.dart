import '../config/api_config.dart';
import '../models/audit_log_model.dart';
import '../models/device_model.dart';
import 'api_client.dart';

class TelemetryService {
  final ApiClient _client;
  TelemetryService({required ApiClient client}) : _client = client;

  /// GET /api/admin/devices -> devices + countries
  Future<({List<Device> devices, List<CountryStat> countries})>
      getDevices() async {
    final body = await _client.get(ApiConfig.adminDevices);
    final devices = (body['devices'] as List<dynamic>? ?? [])
        .map((e) => Device.fromJson(e as Map<String, dynamic>))
        .toList();
    final countries = (body['countries'] as List<dynamic>? ?? [])
        .map((e) => CountryStat.fromJson(e as Map<String, dynamic>))
        .toList();
    return (devices: devices, countries: countries);
  }

  /// GET /api/admin/logs?search=&limit=
  Future<List<AuditLog>> getLogs({String search = '', int limit = 100}) async {
    final body = await _client.get(ApiConfig.adminLogs, query: {
      if (search.isNotEmpty) 'search': search,
      'limit': '$limit',
    });
    return (body['logs'] as List<dynamic>? ?? [])
        .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/admin/freekeys
  Future<Map<String, dynamic>> getFreeKeyData() =>
      _client.get(ApiConfig.adminFreekeys);

  /// PATCH /api/admin/freekeys
  Future<void> saveFreeKeySettings(Map<String, dynamic> settings) async {
    await _client.patch(ApiConfig.adminFreekeys, settings);
  }
}
