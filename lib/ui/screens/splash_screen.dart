import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';
import 'map_screen.dart';

/// Animated splash screen — spider web builds up, then transitions to map.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _webCtrl;

  @override
  void initState() {
    super.initState();
    _webCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    // Sign in anonymously in background
    await ref.read(authServiceProvider).signInAnonymously();

    // Wait for animation + minimum splash time
    await Future.delayed(const Duration(milliseconds: 3000));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, anim, __) => const MapScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _webCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Spider web animation
            AnimatedBuilder(
              animation: _webCtrl,
              builder: (_, __) => CustomPaint(
                size: const Size(180, 180),
                painter: _SplashWebPainter(progress: _webCtrl.value),
              ),
            ),
            const SizedBox(height: 32),
            // Title
            Text(
              'SPIDEY',
              style: GoogleFonts.pressStart2p(
                fontSize: 26,
                color: AppColors.textWhite,
                letterSpacing: 4,
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            Text(
              'TRACKER',
              style: GoogleFonts.pressStart2p(
                fontSize: 18,
                color: AppColors.spiderRed,
                letterSpacing: 6,
              ),
            )
                .animate()
                .fadeIn(delay: 700.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 40),
            // Loading dots
            _LoadingDots().animate().fadeIn(delay: 1200.ms),
          ],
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
          children: List.generate(3, (i) {
            final phase = (_ctrl.value * 3 - i).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.neonBlue
                    .withOpacity(0.3 + 0.7 * sin(phase * pi)),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}

class _SplashWebPainter extends CustomPainter {
  const _SplashWebPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width / 2;

    final paint = Paint()
      ..color = AppColors.neonBlue.withOpacity(0.8 * progress)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rings = 6;
    for (int i = 1; i <= rings; i++) {
      if (i / rings > progress) break;
      final r = maxR * i / rings;
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }

    final spokes = 8;
    for (int i = 0; i < spokes; i++) {
      if (i / spokes > progress) break;
      final angle = i * 2 * pi / spokes - pi / 2;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + maxR * cos(angle), cy + maxR * sin(angle)),
        paint,
      );
    }

    // Center spider emoji
    final textPainter = TextPainter(
      text: TextSpan(
        text: '🕷️',
        style: TextStyle(fontSize: 40 * progress),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashWebPainter old) =>
      old.progress != progress;
}
