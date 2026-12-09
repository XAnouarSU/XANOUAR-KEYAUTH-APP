class AuditLog {
  final String id;
  final String keyCode;
  final String? hwid;
  final String action;
  final bool success;
  final String reason;
  final String? ipAddress;
  final String? countryCode;
  final String? projectName;
  final String createdAt;

  const AuditLog({
    required this.id,
    required this.keyCode,
    this.hwid,
    required this.action,
    required this.success,
    required this.reason,
    this.ipAddress,
    this.countryCode,
    this.projectName,
    required this.createdAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) => AuditLog(
        id: json['id']?.toString() ?? '',
        keyCode: json['key_code'] as String? ?? '',
        hwid: json['hwid'] as String?,
        action: json['action'] as String? ?? '',
        success: json['success'] as bool? ?? false,
        reason: json['reason'] as String? ?? '',
        ipAddress: json['ip_address'] as String?,
        countryCode: json['country_code'] as String?,
        projectName: json['project_name'] as String?,
        createdAt: json['created_at'] as String? ?? '',
      );
}
