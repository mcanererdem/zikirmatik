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
  late final Animation<double> _rise;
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
    final settle = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _rise = Tween<double>(begin: LaunchBrand.startRise, end: 0).animate(settle);
    _glow = Tween<double>(begin: 0.12, end: 0.38).animate(settle);
    _phase = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.94, curve: Curves.easeInOutCubic),
    );
    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 1, curve: Curves.easeOut),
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
          final rise = reduceMotion ? 0.0 : _rise.value;
          final glow = reduceMotion ? 0.28 : _glow.value;
          final phase = reduceMotion ? 1.0 : _phase.value;
          final footerFade = reduceMotion ? 1.0 : _footerFade.value;
          final cloudRise = reduceMotion
              ? 0.0
              : rise / LaunchBrand.startRise;

          return Stack(
            children: [
              Positioned.fill(
                child: LaunchClouds(rise: cloudRise),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(0, rise),
                        child: LaunchMoon(
                          phase: phase,
                          glow: glow,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Text(
                        widget.localizations.launchGreeting,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'Noto Sans Arabic',
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: LaunchBrand.greeting,
                          height: 1.3,
                        ),
                      ),
                    ],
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
      ),
    );
  }
}
