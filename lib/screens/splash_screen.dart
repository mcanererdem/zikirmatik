import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ui/launch_brand.dart';
import '../ui/launch_clouds.dart';
import '../ui/launch_moon.dart';
import '../utils/localizations.dart';

class SplashScreen extends StatefulWidget {
  final AppLocalizations localizations;
  final String version;

  const SplashScreen({
    super.key,
    required this.localizations,
    required this.version,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _moonTravel;
  late final Animation<double> _cloudDrift;
  late final Animation<double> _glow;
  late final Animation<double> _phase;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: LaunchBrand.motion,
    );
    // The moon starts moving on the first frame and keeps moving until the
    // splash ends. A linear path avoids an ease-in pause at the start.
    _moonTravel = CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    );
    _cloudDrift = CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    );
    _glow = Tween<double>(begin: 0.16, end: 0.38).animate(_moonTravel);
    _phase = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 1.0, curve: Curves.linear),
    );
    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.78, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final versionLabel =
        widget.version.trim().isEmpty ? '' : 'v${widget.version}';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: LaunchBrand.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final moonT = reduceMotion ? 1.0 : _moonTravel.value;
          final cloudDrift = reduceMotion ? 0.0 : _cloudDrift.value;
          final glow = reduceMotion ? 0.28 : _glow.value;
          final phase = reduceMotion ? 1.0 : _phase.value;
          final footerFade = reduceMotion ? 1.0 : _footerFade.value;

          return LayoutBuilder(
            builder: (context, constraints) {
              const moonSize = LaunchBrand.moonSize;
              final start = Offset(
                6,
                constraints.maxHeight - moonSize - 18,
              );
              final end = Offset(
                (constraints.maxWidth - moonSize) / 2,
                constraints.maxHeight * 0.40 - moonSize / 2,
              );
              final moonOffset = Offset.lerp(start, end, moonT)!;

              return Stack(
                children: [
                  Positioned.fill(
                    child: LaunchClouds(drift: cloudDrift),
                  ),
                  Positioned(
                    left: moonOffset.dx,
                    top: moonOffset.dy,
                    child: LaunchMoon(
                      phase: phase,
                      glow: glow,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          child: Text(
                            widget.localizations.launchGreeting,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: LaunchBrand.greetingFont,
                              fontSize: 72,
                              fontWeight: FontWeight.w300,
                              color: LaunchBrand.greeting,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Opacity(
                      opacity: footerFade,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (versionLabel.isNotEmpty)
                              Text(
                                versionLabel,
                                style: GoogleFonts.notoSans(
                                  fontSize: 11,
                                  color: LaunchBrand.version,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              LaunchBrand.rightsText,
                              style: GoogleFonts.notoSans(
                                fontSize: 10,
                                color: LaunchBrand.rights,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
