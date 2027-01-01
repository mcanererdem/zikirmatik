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
  late final Animation<double> _grow;
  late final Animation<double> _glow;
  late final Animation<double> _phase;
  late final Animation<double> _greetingFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: LaunchBrand.motion,
    );
    final settle = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _rise = Tween<double>(begin: 28, end: 0).animate(settle);
    _grow = Tween<double>(begin: 0.92, end: 1).animate(settle);
    _glow = Tween<double>(begin: 0.12, end: 0.38).animate(settle);
    _phase = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.88, curve: Curves.easeInOutCubic),
    );
    _greetingFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 1, curve: Curves.easeOut),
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
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final rise = reduceMotion ? 0.0 : _rise.value;
            final grow = reduceMotion ? 1.0 : _grow.value;
            final glow = reduceMotion ? 0.28 : _glow.value;
            final phase = reduceMotion ? 1.0 : _phase.value;
            final fade = reduceMotion ? 1.0 : _greetingFade.value;

            return Stack(
              children: [
                Positioned.fill(
                  child: LaunchClouds(rise: reduceMotion ? 0 : rise / 28),
                ),
                Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform.translate(
                                offset: Offset(0, rise),
                                child: Transform.scale(
                                  scale: grow,
                                  child: LaunchMoon(
                                    phase: phase,
                                    glow: glow,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 36),
                              Opacity(
                                opacity: fade,
                                child: Text(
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: fade,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        child: Column(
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
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
