/// Short label for a saved export path. Full filesystem paths are too long
/// for a toast and are not useful on the phone.
String exportDisplayName(String path) {
  final normalized = path.replaceAll('\\', '/');
  final slash = normalized.lastIndexOf('/');
  if (slash >= 0 && slash < normalized.length - 1) {
    return normalized.substring(slash + 1);
  }
  return path;
}
