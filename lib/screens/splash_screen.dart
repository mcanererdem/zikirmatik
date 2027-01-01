import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ui/launch_brand.dart';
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
    _rise = Tween<double>(begin: 14, end: 0).animate(settle);
    _grow = Tween<double>(begin: 0.88, end: 1).animate(settle);
    _glow = Tween<double>(begin: 0.12, end: 0.38).animate(settle);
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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final rise = reduceMotion ? 0.0 : _rise.value;
                final grow = reduceMotion ? 1.0 : _grow.value;
                final glow = reduceMotion ? 0.28 : _glow.value;
                final fade = reduceMotion ? 1.0 : _greetingFade.value;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.translate(
                      offset: Offset(0, rise),
                      child: Transform.scale(
                        scale: grow,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: LaunchBrand.crescent.withValues(
                                  alpha: glow,
                                ),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            LaunchBrand.markAsset,
                            width: 120,
                            height: 120,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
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
                    if (versionLabel.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      Opacity(
                        opacity: fade,
                        child: Text(
                          versionLabel,
                          style: GoogleFonts.notoSans(
                            fontSize: 13,
                            color: LaunchBrand.version,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
