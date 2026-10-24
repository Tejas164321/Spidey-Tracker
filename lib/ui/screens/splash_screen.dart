import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_providers.dart';
import 'map_screen.dart';

/// Animated splash screen — authentic comic-style Spider web shoots & weaves,
/// reveals the heroic Spider emblem and the official "Friendly Neighborhood" tagline.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _webCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _webCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    // Initiate anonymous sign-in concurrently in background
    try {
      ref.read(authServiceProvider).signInAnonymously().catchError((e) {
        debugPrint('Anonymous sign-in bypassed: $e');
        return null;
      });
    } catch (e) {
      debugPrint('Auth service error: $e');
    }

    // 2.7-second splash timer so user can admire the detailed comic web animation
    await Future.delayed(const Duration(milliseconds: 2700));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MapScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _webCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── 1. Authentic Comic Spider-Web Animation ────────
                AnimatedBuilder(
                  animation: Listenable.merge([_webCtrl, _pulseCtrl]),
                  builder: (_, __) => CustomPaint(
                    size: const Size(200, 200),
                    painter: _AccurateComicSpiderWebPainter(
                      progress: _webCtrl.value,
                      pulse: _pulseCtrl.value,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── 2. Comic Title Typography ─────────────────────
                Text(
                  'SPIDEY',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 28,
                    color: AppColors.textWhite,
                    letterSpacing: 4,
                    shadows: [
                      const Shadow(
                        color: Colors.black,
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                      Shadow(
                        color: AppColors.neonBlue.withValues(alpha: 0.6),
                        offset: const Offset(0, 0),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 600.ms)
                    .slideY(begin: 0.25, end: 0),

                const SizedBox(height: 6),

                Text(
                  'TRACKER',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 20,
                    color: AppColors.spiderRed,
                    letterSpacing: 6,
                    shadows: [
                      const Shadow(
                        color: Colors.black,
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                      Shadow(
                        color: AppColors.spiderRed.withValues(alpha: 0.8),
                        offset: const Offset(0, 0),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms)
                    .slideY(begin: 0.25, end: 0),

                const SizedBox(height: 18),

                // ── 3. Friendly Neighborhood Tagline Badge ─────────
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.deepBlue.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.neonBlue.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonBlue.withValues(alpha: 0.25),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🕸️', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppStrings.heroTagline,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6.5,
                            color: Colors.white,
                            height: 1.5,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 900.ms, duration: 600.ms)
                    .slideY(begin: 0.2, end: 0),

                const SizedBox(height: 36),

                // ── 4. Tactile Cyber Loading Dots ──────────────────
                _LoadingDots().animate().fadeIn(delay: 1100.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(4, (i) {
            final phase = (_ctrl.value * 4 - i).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: i.isEven
                    ? AppColors.neonBlue
                        .withValues(alpha: 0.3 + 0.7 * sin(phase * pi))
                    : AppColors.spiderRed
                        .withValues(alpha: 0.3 + 0.7 * sin(phase * pi)),
                borderRadius: BorderRadius.circular(2), // Pixelated square dots
                boxShadow: [
                  BoxShadow(
                    color: (i.isEven ? AppColors.neonBlue : AppColors.spiderRed)
                        .withValues(alpha: 0.6 * sin(phase * pi)),
                    blurRadius: 4,
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

/// Authentic comic-style Spider-Man web:
/// 12 radial spokes + inward-curving (sagging) polygonal strands + glowing dew joints.
class _AccurateComicSpiderWebPainter extends CustomPainter {
  const _AccurateComicSpiderWebPainter({
    required this.progress,
    required this.pulse,
  });

  final double progress;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width / 2;

    const numSpokes = 12; // 12 radial spokes for authentic density
    const numTiers = 7; // 7 inward-sagging spiral tiers

    final spokePaint = Paint()
      ..color = AppColors.neonBlue
          .withValues(alpha: (0.4 + 0.6 * progress).clamp(0.0, 1.0))
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.25 * progress)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = AppColors.neonBlue
      ..style = PaintingStyle.fill;

    // ── 1. Shoot 12 Radial Spokes outward (0.0 to 0.4 progress) ────
    final spokeProgress = (progress / 0.4).clamp(0.0, 1.0);
    final currentR = maxR * spokeProgress;

    for (int i = 0; i < numSpokes; i++) {
      final angle = i * 2 * pi / numSpokes - pi / 2;
      final ex = cx + currentR * cos(angle);
      final ey = cy + currentR * sin(angle);
      canvas.drawLine(Offset(cx, cy), Offset(ex, ey), spokePaint);
    }

    // ── 2. Weave Inward-Sagging Comic Web Strands (NOT circular!) ──
    if (progress > 0.25) {
      final webProgress = ((progress - 0.25) / 0.65).clamp(0.0, 1.0);
      final activeTiers = (numTiers * webProgress).ceil();

      for (int tier = 1; tier <= activeTiers && tier <= numTiers; tier++) {
        final r = maxR * (0.22 + 0.78 * (tier / numTiers));
        final tierAlpha = (webProgress * numTiers - tier + 1).clamp(0.0, 1.0);

        final tierStrandPaint = Paint()
          ..color = Colors.white
              .withValues(alpha: (0.45 + 0.55 * tierAlpha) * progress)
          ..strokeWidth = 1.3
          ..style = PaintingStyle.stroke;

        // Build inward-sagging comic polygon for this tier
        final path = Path();
        for (int i = 0; i < numSpokes; i++) {
          final theta1 = i * 2 * pi / numSpokes - pi / 2;
          final nextSpoke = (i + 1) % numSpokes;
          final theta2 = nextSpoke * 2 * pi / numSpokes - pi / 2;

          final p1 = Offset(cx + r * cos(theta1), cy + r * sin(theta1));
          final p2 = Offset(cx + r * cos(theta2), cy + r * sin(theta2));

          // Comic Web Curve: control point sags inward toward center by 0.82
          final midTheta = theta1 + (2 * pi / numSpokes) / 2;
          final sagR = r * 0.82;
          final ctrl =
              Offset(cx + sagR * cos(midTheta), cy + sagR * sin(midTheta));

          if (i == 0) {
            path.moveTo(p1.dx, p1.dy);
          }
          path.quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);

          // Draw glowing web joint nodes at intersections
          if (tierAlpha > 0.4) {
            canvas.drawCircle(p1, 1.8, nodePaint);
          }
        }
        path.close();

        // Draw neon glow & crisp white web thread
        canvas.drawPath(path, glowPaint);
        canvas.drawPath(path, tierStrandPaint);
      }
    }

    // ── 3. Center Spider Hero Emblem / Eye Lens Reveal ─────────────
    if (progress > 0.45) {
      final coreProgress = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      final coreScale = Curves.elasticOut.transform(coreProgress);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(coreScale * (1.0 + 0.05 * pulse));

      // Spider Crimson emblem disc
      final bgPaint = Paint()
        ..color = AppColors.spiderRed.withValues(alpha: 0.95 * coreProgress)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset.zero, 25, bgPaint);

      // Thick black comic ink rim
      final borderPaint = Paint()
        ..color = Colors.black
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(Offset.zero, 25, borderPaint);

      // Spider emblem text
      final textPainter = TextPainter(
        text: const TextSpan(
          text: '🕷️',
          style: TextStyle(fontSize: 26),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AccurateComicSpiderWebPainter old) =>
      old.progress != progress || old.pulse != pulse;
}
