import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ui/launch_brand.dart';
import '../utils/localizations.dart';

class SplashScreen extends StatelessWidget {
  final AppLocalizations localizations;
  final String version;

  const SplashScreen({
    super.key,
    required this.localizations,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    final versionLabel = version.trim().isEmpty ? '' : 'v$version';

    return Scaffold(
      backgroundColor: LaunchBrand.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  LaunchBrand.markAsset,
                  width: 120,
                  height: 120,
                  filterQuality: FilterQuality.medium,
                ),
                const SizedBox(height: 28),
                Text(
                  localizations.launchGreeting,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.notoSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: LaunchBrand.greeting,
                    height: 1.3,
                  ),
                ),
                if (versionLabel.isNotEmpty) ...[
                  const SizedBox(height: 36),
                  Text(
                    versionLabel,
                    style: GoogleFonts.notoSans(
                      fontSize: 13,
                      color: LaunchBrand.version,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
