class Device {
  final String id;
  final String keyCode;
  final String hwid;
  final String status;
  final String? projectName;
  final String? lastIp;
  final String? lastSeenAt;
  final String? countryCode;

  const Device({
    required this.id,
    required this.keyCode,
    required this.hwid,
    required this.status,
    this.projectName,
    this.lastIp,
    this.lastSeenAt,
    this.countryCode,
  });

  factory Device.fromJson(Map<String, dynamic> json) => Device(
        id: json['id']?.toString() ?? '',
        keyCode: json['key_code'] as String? ?? '',
        hwid: json['hwid'] as String? ?? '',
        status: json['status'] as String? ?? '',
        projectName: json['project_name'] as String?,
        lastIp: json['last_ip'] as String?,
        lastSeenAt: json['last_seen_at'] as String?,
        countryCode: json['country_code'] as String?,
      );
}

class CountryStat {
  final String countryCode;
  final int requests;
  final int keysSeen;

  const CountryStat({
    required this.countryCode,
    required this.requests,
    required this.keysSeen,
  });

  factory CountryStat.fromJson(Map<String, dynamic> json) => CountryStat(
        countryCode: json['country_code'] as String? ?? '',
        requests: int.tryParse(json['requests']?.toString() ?? '0') ?? 0,
        keysSeen: int.tryParse(json['keys_seen']?.toString() ?? '0') ?? 0,
      );
}
