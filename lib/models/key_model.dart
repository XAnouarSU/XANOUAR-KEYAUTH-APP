class LicenseKey {
  final String id;
  final String keyCode;
  final String? hwid;
  final String status; // active | expired | revoked | banned
  final String? expiresAt;
  final int maxDevices;
  final String note;
  final String? lastIp;
  final String? lastSeenAt;
  final String createdAt;
  final String updatedAt;
  final String? projectId;
  final String? projectName;

  const LicenseKey({
    required this.id,
    required this.keyCode,
    this.hwid,
    required this.status,
    this.expiresAt,
    required this.maxDevices,
    required this.note,
    this.lastIp,
    this.lastSeenAt,
    required this.createdAt,
    required this.updatedAt,
    this.projectId,
    this.projectName,
  });

  factory LicenseKey.fromJson(Map<String, dynamic> json) => LicenseKey(
        id: json['id']?.toString() ?? '',
        keyCode: json['key_code'] as String? ?? '',
        hwid: json['hwid'] as String?,
        status: json['status'] as String? ?? 'active',
        expiresAt: json['expires_at'] as String?,
        maxDevices: int.tryParse(json['max_devices']?.toString() ?? '1') ?? 1,
        note: json['note'] as String? ?? '',
        lastIp: json['last_ip'] as String?,
        lastSeenAt: json['last_seen_at'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
        projectId: json['project_id']?.toString(),
        projectName: json['project_name'] as String?,
      );

  bool get isLifetime => expiresAt == null;
  bool get isActive => status == 'active';
}
