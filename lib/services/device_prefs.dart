import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the access-hub inputs and a per-install device ID.
class DevicePrefs {
  static const _kHwid = 'hub_hwid';
  static const _kProject = 'hub_project_key';
  static const _kInstallId = 'hub_install_id';

  Future<({String hwid, String projectKey})> load() async {
    final p = await SharedPreferences.getInstance();
    return (
      hwid: p.getString(_kHwid) ?? '',
      projectKey: p.getString(_kProject) ?? '',
    );
  }

  Future<void> save({required String hwid, required String projectKey}) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kHwid, hwid);
    await p.setString(_kProject, projectKey);
  }

  /// Random per-install identifier (not a hardware ID).
  Future<String> getOrCreateInstallId() async {
    final p = await SharedPreferences.getInstance();
    final existing = p.getString(_kInstallId);
    if (existing != null && existing.isNotEmpty) return existing;
    final rnd = Random.secure();
    final hex = List.generate(16, (_) => rnd.nextInt(16).toRadixString(16))
        .join()
        .toUpperCase();
    final id = 'XA-$hex';
    await p.setString(_kInstallId, id);
    return id;
  }
}
