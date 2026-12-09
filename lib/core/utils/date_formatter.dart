/// Formats ISO-8601 timestamps from the API into compact strings.
class DateFormatter {
  DateFormatter._();

  static String relative(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '—';
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    return short(dt);
  }

  static String short(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String expiry(String? iso) {
    if (iso == null || iso.isEmpty) return 'Lifetime';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return 'Lifetime';
    final diff = dt.toUtc().difference(DateTime.now().toUtc());
    if (diff.isNegative) return 'Expired';
    if (diff.inDays >= 365) {
      return '${(diff.inDays / 365).floor()}y ${diff.inDays % 365}d';
    }
    if (diff.inDays >= 1) return '${diff.inDays}d ${diff.inHours % 24}h';
    return '${diff.inHours}h ${diff.inMinutes % 60}m';
  }
}
