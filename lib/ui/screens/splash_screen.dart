import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../widgets/splash/splash_background.dart';
import '../widgets/splash/splash_branding.dart';
import '../widgets/splash/splash_cute_web_loader.dart';
import '../widgets/splash/splash_pixel_sprite.dart';
import '../widgets/splash/splash_web_thread.dart';
import 'map_screen.dart';

/// Spider-Man Pixel Theme Splash Screen:
/// - Background: 6-stop vertical linear gradient with retro scanlines, top ceiling
///   web mesh, and corner web clusters.
/// - Web String: Ultra-detailed braided silk thread with double-helix weave,
///   viscous silk droplets with specular glints, and ceiling/sprite anchor knots.
/// - Hanging Sprite: 17x27 upside-down Spider-Man pixel-art with smooth eye-blinking
///   during descent and idle.
/// - Spidey Tracker Branding: Exact 610x289 SVG pixel branding with neon glow shadow.
/// - Cute Web Mesh Loader: Progressive 8-spoke 4-tier web weave with active spark
///   and animated telemetry.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _dropCtrl;
  late final AnimationController _swingCtrl;
  late final AnimationController _blinkCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _loaderCtrl;
  late final AnimationController _pulseCtrl;

  late final Animation<double> _dropAnim;
  late final Animation<double> _logoFadeAnim;
  late final Animation<double> _logoSlideAnim;
  late final Animation<double> _loaderFadeAnim;

  Timer? _idleBlinkTimer;
  double _exitOpacity = 1.0;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // ── 1. Edge-to-Edge System Bar Styling ────────────────────────────
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppTheme.backgroundBottom,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // ── 2. Slow Graceful Descent Controller: 1900ms ───────────────────
    _dropCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );

    _dropAnim = CurvedAnimation(
      parent: _dropCtrl,
      curve: Curves.easeOutCubic,
    );

    // ── 3. Hypnotic Pendulum Sway: 3200ms loop ────────────────────────
    _swingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // ── 4. Expressive Eye Blink Controller: 240ms ─────────────────────
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );

    // ── 5. Spidey Tracker Branding Entrance: 900ms ────────────────────
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoFadeAnim = CurvedAnimation(
      parent: _logoCtrl,
      curve: Curves.easeOut,
    );

    _logoSlideAnim = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _logoCtrl,
        curve: Curves.easeOutCubic,
      ),
    );

    // ── 6. Web Loader Weave Progress: 3000ms ──────────────────────────
    _loaderCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _loaderFadeAnim = CurvedAnimation(
      parent: _loaderCtrl,
      curve: const Interval(0.0, 0.25, curve: Curves.easeIn),
    );

    // ── 7. Breathing Glow Pulse: 1500ms loop ──────────────────────────
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // ── 8. Orchestrate Sequence ───────────────────────────────────────
    // Start descent
    _dropCtrl.forward().then((_) {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _swingCtrl.repeat(reverse: true);
    });

    // Eye-blink mid-descent as Spider-Man glides down smoothly
    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      _triggerBlink();
    });

    // Secondary blink after settling
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      _triggerBlink();
    });

    // Periodic idle blink every 3.2s
    _idleBlinkTimer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (mounted) _triggerBlink();
    });

    // Logo entrance starts at 950ms
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) _logoCtrl.forward();
    });

    // Cute web loader weave begins at 1150ms
    Future.delayed(const Duration(milliseconds: 1150), () {
      if (mounted) _loaderCtrl.forward();
    });

    _initAndNavigate();
  }

  void _triggerBlink() {
    if (!mounted || _blinkCtrl.isAnimating) return;
    _blinkCtrl.forward().then((_) {
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 70), () {
          if (mounted) _blinkCtrl.reverse();
        });
      }
    });
  }

  Future<void> _initAndNavigate() async {
    // Background anonymous sign-in attempt
    try {
      ref.read(authServiceProvider).signInAnonymously().catchError((e) {
        debugPrint('Anonymous sign-in bypassed: $e');
        return null;
      });
    } catch (e) {
      debugPrint('Auth service init: $e');
    }

    // Unhurried premium splash duration: ~4.6s total presentation
    await Future.delayed(const Duration(milliseconds: 4600));
    if (!mounted || _navigated) return;

    // Smooth exit fade
    setState(() {
      _exitOpacity = 0.0;
    });

    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted || _navigated) return;
    _navigated = true;

    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MapScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _idleBlinkTimer?.cancel();
    _dropCtrl.dispose();
    _swingCtrl.dispose();
    _blinkCtrl.dispose();
    _logoCtrl.dispose();
    _loaderCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundTop,
      body: AnimatedOpacity(
        duration: const Duration(milliseconds: 450),
        opacity: _exitOpacity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenW = constraints.maxWidth;
            final screenH = constraints.maxHeight;

            // Character sizing: ~33% of width, keeping exact 17:27 aspect ratio
            final spriteW = (screenW * 0.33).clamp(115.0, 195.0);
            final spriteH = spriteW * (27.0 / 17.0);

            // Web thread width is 1 pixel unit (1/17 of sprite width)
            final threadW = spriteW / 17.0;

            // Spider-Man resting position: upper-mid section so branding + loader fit below
            final targetSpriteY = (screenH * 0.34) - (spriteH / 2.0);
            final startY = -spriteH - 50.0;

            // Positioning for branding logo and cute web loader
            final logoTop = targetSpriteY + spriteH + 16.0;

            return Stack(
              fit: StackFit.expand,
              children: [
                // ── 1. Background + Scanlines + Top Web Mesh + Corner Webs
                const Positioned.fill(
                  child: SplashBackground(),
                ),

                // ── 2. Hanging Spider-Man Character + Web Silk Thread ─
                AnimatedBuilder(
                  animation: Listenable.merge([_dropCtrl, _swingCtrl, _blinkCtrl]),
                  builder: (context, _) {
                    final dropVal = _dropAnim.value;
                    final currentSpriteY =
                        startY + (targetSpriteY - startY) * dropVal;
                    final currentThreadH =
                        currentSpriteY > 0 ? currentSpriteY : 0.0;

                    // Pendulum swing angle
                    final swingAngle = _dropCtrl.isCompleted
                        ? math.sin(_swingCtrl.value * math.pi * 2.0) *
                            (3.4 * math.pi / 180.0)
                        : 0.0;

                    return Transform(
                      alignment: Alignment.topCenter,
                      transform: Matrix4.rotationZ(swingAngle),
                      child: Stack(
                        children: [
                          // Detailed Braided Silk String
                          if (currentThreadH > 0)
                            Positioned(
                              top: 0,
                              left: (screenW - threadW) / 2.0,
                              child: SplashWebThread(
                                height: currentThreadH,
                                threadWidth: threadW,
                                swingPhase: _swingCtrl.value,
                              ),
                            ),

                          // 17x27 Pixel Spider-Man with Smooth Eye Blinking
                          Positioned(
                            top: currentSpriteY,
                            left: (screenW - spriteW) / 2.0,
                            child: SplashPixelSprite(
                              width: spriteW,
                              height: spriteH,
                              blinkProgress: _blinkCtrl.value,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // ── 3. Spidey Tracker Branding Logo ───────────────────
                Positioned(
                  top: logoTop,
                  left: 20,
                  right: 20,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_logoCtrl, _pulseCtrl]),
                      builder: (context, _) {
                        return SplashBranding(
                          fadeProgress: _logoFadeAnim.value,
                          slideProgress: _logoSlideAnim.value,
                          glowPulse: _pulseCtrl.value,
                          maxWidth: screenW,
                        );
                      },
                    ),
                  ),
                ),

                // ── 4. Cute Progressive Spider Web Mesh Loader ────────
                Positioned(
                  bottom: math.max(screenH * 0.06, 24.0),
                  left: 0,
                  right: 0,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_loaderCtrl, _pulseCtrl]),
                      builder: (context, _) {
                        return FadeTransition(
                          opacity: _loaderFadeAnim,
                          child: SplashCuteWebLoader(
                            progress: _loaderCtrl.value,
                            pulse: _pulseCtrl.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
