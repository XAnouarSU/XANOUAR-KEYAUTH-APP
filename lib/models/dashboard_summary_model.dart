int _int(dynamic v) => int.tryParse(v?.toString() ?? '0') ?? 0;

/// Key metrics from GET /api/admin/keys -> metrics object
class KeyMetrics {
  final int total;
  final int active;
  final int bound;
  final int expiredRevoked;
  final int expired;
  final int revoked;
  final int banned;

  const KeyMetrics({
    required this.total,
    required this.active,
    required this.bound,
    required this.expiredRevoked,
    required this.expired,
    required this.revoked,
    required this.banned,
  });

  factory KeyMetrics.fromJson(Map<String, dynamic> json) => KeyMetrics(
        total: _int(json['total']),
        active: _int(json['active']),
        bound: _int(json['bound']),
        expiredRevoked: _int(json['expired_revoked']),
        expired: _int(json['expired']),
        revoked: _int(json['revoked']),
        banned: _int(json['banned']),
      );

  static const empty = KeyMetrics(
      total: 0, active: 0, bound: 0, expiredRevoked: 0,
      expired: 0, revoked: 0, banned: 0);
}

/// Pagination from GET /api/admin/keys -> pagination object
class Pagination {
  final int page;
  final int pageSize;
  final int total;
  final int pageCount;

  const Pagination({
    required this.page,
    required this.pageSize,
    required this.total,
    required this.pageCount,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: _int(json['page'] ?? 1),
        pageSize: _int(json['pageSize'] ?? 20),
        total: _int(json['total']),
        pageCount: _int(json['pageCount'] ?? 1),
      );
}
