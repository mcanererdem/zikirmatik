import 'package:package_info_plus/package_info_plus.dart';

/// Reads the running package version. Empty when the platform cannot report it.
Future<String> currentAppVersion() async {
  try {
    final version = (await PackageInfo.fromPlatform()).version.trim();
    if (version.isNotEmpty) return version;
  } catch (_) {}
  return '';
}
