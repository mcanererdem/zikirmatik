/// Profile photos may be loaded only from this project's public avatars bucket.
class AvatarUrlAllowlist {
  AvatarUrlAllowlist._();

  static const String host = 'tkhdemvsbzjiofgpnbcn.supabase.co';
  static const String publicAvatarsPrefix =
      '/storage/v1/object/public/avatars/';

  static bool isAllowed(String? raw) {
    if (raw == null) return false;
    final value = raw.trim();
    if (value.isEmpty) return false;

    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    if (uri.scheme != 'https') return false;
    if (uri.host != host) return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.hasPort && uri.port != 443) return false;
    if (!uri.path.startsWith(publicAvatarsPrefix)) return false;

    final objectPath = uri.path.substring(publicAvatarsPrefix.length);
    if (objectPath.isEmpty || objectPath.contains('..')) return false;
    return true;
  }

  static String? sanitize(String? raw) => isAllowed(raw) ? raw!.trim() : null;

  static String? sanitizeDynamic(dynamic raw) {
    if (raw is! String) return null;
    return sanitize(raw);
  }

  /// Object name inside the avatars bucket, or null if the URL is not allowed.
  static String? objectName(String? raw) {
    final allowed = sanitize(raw);
    if (allowed == null) return null;
    final path = Uri.parse(allowed).path;
    final name = path.substring(publicAvatarsPrefix.length);
    if (name.isEmpty || name.contains('/')) {
      // Keep nested paths only when every segment is a simple object key.
      final parts = name.split('/');
      if (parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
        return null;
      }
    }
    return name;
  }
}
