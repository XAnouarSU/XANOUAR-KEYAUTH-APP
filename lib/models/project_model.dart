class Project {
  final String id;
  final String name;
  final String publicKey;
  final bool enabled;
  final String announcement;
  final String latestVersion;
  final String updateUrl;
  final int autoExpireDays;
  final String? expiresAt;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;
  final int licenseCount;

  const Project({
    required this.id,
    required this.name,
    required this.publicKey,
    required this.enabled,
    required this.announcement,
    required this.latestVersion,
    required this.updateUrl,
    required this.autoExpireDays,
    this.expiresAt,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    this.licenseCount = 0,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        publicKey: json['public_key'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? false,
        announcement: json['announcement'] as String? ?? '',
        latestVersion: json['latest_version'] as String? ?? '',
        updateUrl: json['update_url'] as String? ?? '',
        autoExpireDays:
            int.tryParse(json['auto_expire_days']?.toString() ?? '60') ?? 60,
        expiresAt: json['expires_at'] as String?,
        deletedAt: json['deleted_at'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
        licenseCount:
            int.tryParse(json['license_count']?.toString() ?? '0') ?? 0,
      );

  Map<String, dynamic> toUpdateJson() => {
        'projectId': id,
        'name': name,
        'enabled': enabled,
        'announcement': announcement,
        'latestVersion': latestVersion,
        'updateUrl': updateUrl,
        'autoExpireDays': autoExpireDays,
      };
}
