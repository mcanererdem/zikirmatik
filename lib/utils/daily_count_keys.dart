/// Parses on-device daily counter keys.
///
/// The app writes `daily_count_YYYY_M_D`. Older reads also looked for
/// `daily_count_YYYY_M_D_userId`. A date is counted once, preferring the
/// canonical key when both forms exist.
class DailyCountKeys {
  static DateTime? parseDate(String key, {String? userId}) {
    if (!key.startsWith('daily_count_')) return null;
    final parts = key.split('_');
    if (parts.length < 5) return null;
    final year = int.tryParse(parts[2]);
    final month = int.tryParse(parts[3]);
    final day = int.tryParse(parts[4]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    if (parts.length > 5) {
      final suffix = parts.sublist(5).join('_');
      if (userId == null || suffix != userId) return null;
    }
    return DateTime(year, month, day);
  }

  static bool isCanonical(String key) {
    return key.startsWith('daily_count_') && key.split('_').length == 5;
  }

  static String canonicalKey(DateTime date) {
    return 'daily_count_${date.year}_${date.month}_${date.day}';
  }

  static String legacyKey(DateTime date, String userId) {
    return '${canonicalKey(date)}_$userId';
  }

  /// Prefers the key the counter writes. Falls back to a leftover user-suffixed
  /// key only when the canonical key was never stored.
  static int readCount({
    required int? canonicalCount,
    required int? legacyCount,
  }) {
    if (canonicalCount != null) return canonicalCount;
    return legacyCount ?? 0;
  }
}
