import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_providers.dart';
import '../widgets/spidey_avatar_badge.dart';
import 'map_screen.dart';

/// Ultra-Detailed Spider-Man Splash Screen:
/// - Rich halftone comic newsprint & blueprint web texture background (no plain background!)
/// - Progressive Strand-by-Strand Weaving Spider-Web Loader (the web IS the progressive loader!)
/// - Traveling luminous silk spinneret spark, catenary sagging rings, glowing joint droplets
/// - Center high-detail 2D Comic Spider-Man Face Component (interactive & animated)
/// - Integrated real-time percentage & status telemetry (removed separate dots loader)
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _webCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _curvedWeb;
  int _avatarIndex = 0; // Starts with Classic Peter Parker (Earth-616)

  @override
  void initState() {
    super.initState();
    // Smooth, cinematic 3.8s loader weaving animation
    _webCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );

    _curvedWeb = CurvedAnimation(
      parent: _webCtrl,
      curve: Curves.easeInOutCubic,
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _webCtrl.forward();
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

    // Wait until web loader weaving completes smoothly and radiates 100%
    await Future.delayed(const Duration(milliseconds: 4200));

    if (mounted) {
      HapticFeedback.heavyImpact();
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
      backgroundColor: const Color(0xFF040812),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Detailed Halftone Comic Newsprint & Web Blueprint Background ──
          Positioned.fill(
            child: CustomPaint(
              painter: _SpideySplashBackgroundTexturePainter(),
            ),
          ),

          // ── 2. Splash Screen Foreground Content ─────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ── Spider-Web IS The Progressive Loader ──────────
                      AnimatedBuilder(
                        animation: Listenable.merge([_webCtrl, _pulseCtrl]),
                        builder: (_, __) {
                          final p = _curvedWeb.value;
                          final pulse = _pulseCtrl.value;

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 230,
                                height: 230,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Progressive Weaving Silk Web
                                    CustomPaint(
                                      size: const Size(230, 230),
                                      painter: _DetailedWeavingSpiderWebLoaderPainter(
                                        progress: p,
                                        pulse: pulse,
                                      ),
                                    ),

                                    // Center High-Detail Spider-Man Face Component
                                    _buildCenterSpideyFace(p, pulse),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Real-Time Weaving Loader Telemetry Readout
                              _buildWeavingLoaderStatus(p),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // ── Comic Title Typography ─────────────────────────
                      Text(
                        'SPIDEY',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 26,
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
                              blurRadius: 14,
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 250.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 6),

                      Text(
                        'TRACKER',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 19,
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
                          .fadeIn(delay: 500.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 16),

                      // ── Friendly Neighborhood Tagline Badge ────────────
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.deepBlue.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.neonBlue.withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonBlue.withValues(alpha: 0.25),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🕷️', style: TextStyle(fontSize: 14)),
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
                          .fadeIn(delay: 800.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Center Spider-Man Face Component with elastic entrance & interactive multiverse cycle
  Widget _buildCenterSpideyFace(double progress, double pulse) {
    final scaleProgress = (progress / 0.25).clamp(0.0, 1.0);
    final elasticScale = Curves.elasticOut.transform(scaleProgress) * (1.0 + 0.03 * pulse);
    final activeStyle = SpideyAvatarStyle.values[_avatarIndex];

    return Transform.scale(
      scale: elasticScale,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() {
            _avatarIndex = (_avatarIndex + 1) % SpideyAvatarStyle.values.length;
          });
        },
        child: Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF070E1C),
            border: Border.all(
              color: activeStyle.themeColor.withValues(alpha: 0.85 + 0.15 * pulse),
              width: 2.4,
            ),
            boxShadow: [
              BoxShadow(
                color: activeStyle.themeColor.withValues(alpha: 0.55),
                blurRadius: 16,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: AppColors.neonBlue.withValues(alpha: 0.35 * pulse),
                blurRadius: 22,
                spreadRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.all(5),
          child: ClipOval(
            child: SpideyAvatarBadge(
              style: activeStyle,
              size: 56,
              showBorder: true,
            ),
          ),
        ),
      ),
    );
  }

  /// Real-Time loader status component directly driven by web weaving progress
  Widget _buildWeavingLoaderStatus(double progress) {
    final pct = (progress * 100).clamp(0, 100).toInt();

    String statusText;
    Color statusColor;

    if (progress < 0.24) {
      statusText = 'DEPLOYING SILK ANCHORS...';
      statusColor = AppColors.neonBlue;
    } else if (progress < 0.65) {
      statusText = 'WEAVING MULTIVERSE WEB MESH...';
      statusColor = const Color(0xFF00FFCC);
    } else if (progress < 0.92) {
      statusText = 'SYNCHRONIZING HERO SENSORS...';
      statusColor = AppColors.goldenYellow;
    } else {
      statusText = 'SPIDER-GRID ONLINE! READY.';
      statusColor = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xB3081224),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.6),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tactical rotating radar indicator
          Transform.rotate(
            angle: progress * math.pi * 4,
            child: const Text('🕸️', style: TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Text(
            '$statusText [$pct%]',
            style: GoogleFonts.pressStart2p(
              fontSize: 6.0,
              color: statusColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rich Background Painter:
/// 1. Deep radial multiverse vignette (dark midnight navy to noir black)
/// 2. Authentic vintage comic halftone newsprint dot matrix
/// 3. Faint geometric Spider-Man blueprint grid & radar concentric guide rings
/// 4. Tactical corner pixel-art telemetry brackets with micro text
class _SpideySplashBackgroundTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // ── 1. Deep Multiverse Radial Vignette ─────────────────────────────
    final vignettePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment.center,
        radius: 0.95,
        colors: [
          Color(0xFF0C1628), // Deep Spider-Tech Navy
          Color(0xFF060B14),
          Color(0xFF020408), // Vignette Noir Edge
        ],
        stops: [0.0, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), vignettePaint);

    // ── 2. Subtle Halftone Comic Screen Dot Pattern ───────────────────
    final dotPaint = Paint()
      ..color = const Color(0x1800BFFF) // Faint cyan halftone ink
      ..style = PaintingStyle.fill;

    const spacing = 18.0;
    for (double x = 8.0; x < w; x += spacing) {
      for (double y = 8.0; y < h; y += spacing) {
        // Vary dot radius subtly based on distance from center for halftone falloff
        final dist = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
        final factor = (dist / (w * 0.7)).clamp(0.4, 1.2);
        canvas.drawCircle(Offset(x, y), 1.1 * factor, dotPaint);
      }
    }

    // ── 3. Geometric Spider-Web Blueprint Coordinates ─────────────────
    final blueprintPaint = Paint()
      ..color = const Color(0x1F00BFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Concentric radar guide circles
    for (final r in [w * 0.28, w * 0.50, w * 0.72, w * 0.94]) {
      canvas.drawCircle(Offset(cx, cy), r, blueprintPaint);
    }

    // Blueprint diagonal cross-hairs
    final angles = [
      math.pi / 6,
      math.pi / 3,
      math.pi / 2,
      2 * math.pi / 3,
      5 * math.pi / 6,
      math.pi,
      7 * math.pi / 6,
      4 * math.pi / 3,
      3 * math.pi / 2,
      5 * math.pi / 3,
      11 * math.pi / 6,
      2 * math.pi,
    ];
    for (final theta in angles) {
      final p2 = Offset(cx + math.cos(theta) * (w * 0.95), cy + math.sin(theta) * (w * 0.95));
      canvas.drawLine(Offset(cx, cy), p2, blueprintPaint);
    }

    // ── 4. Corner Pixel-Art Telemetry Brackets ────────────────────────
    final cornerPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    const bMargin = 16.0;
    const bLen = 22.0;

    // Top-Left
    canvas.drawLine(const Offset(bMargin, bMargin), const Offset(bMargin + bLen, bMargin), cornerPaint);
    canvas.drawLine(const Offset(bMargin, bMargin), const Offset(bMargin, bMargin + bLen), cornerPaint);

    // Top-Right
    canvas.drawLine(Offset(w - bMargin, bMargin), Offset(w - bMargin - bLen, bMargin), cornerPaint);
    canvas.drawLine(Offset(w - bMargin, bMargin), Offset(w - bMargin, bMargin + bLen), cornerPaint);

    // Bottom-Left
    canvas.drawLine(Offset(bMargin, h - bMargin), Offset(bMargin + bLen, h - bMargin), cornerPaint);
    canvas.drawLine(Offset(bMargin, h - bMargin), Offset(bMargin, h - bMargin - bLen), cornerPaint);

    // Bottom-Right
    canvas.drawLine(Offset(w - bMargin, h - bMargin), Offset(w - bMargin - bLen, h - bMargin), cornerPaint);
    canvas.drawLine(Offset(w - bMargin, h - bMargin), Offset(w - bMargin, h - bMargin - bLen), cornerPaint);

    // Corner Telemetry Strings
    _drawCornerLabel(canvas, 'SECTOR-616', const Offset(bMargin + 4, bMargin + 4));
    _drawCornerLabel(canvas, 'RADAR-ONLINE', Offset(w - bMargin - 66, bMargin + 4));
    _drawCornerLabel(canvas, 'MULTIVERSE-NET', Offset(bMargin + 4, h - bMargin - 12));
    _drawCornerLabel(canvas, 'BUGLE-SYS', Offset(w - bMargin - 52, h - bMargin - 12));
  }

  void _drawCornerLabel(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.pressStart2p(
          fontSize: 5.0,
          color: AppColors.neonBlue.withValues(alpha: 0.35),
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ultra-Detailed Progressive Weaving Spider-Web Loader:
/// The web ITSELF is the loader!
/// - Phase 1 (0.0 to 0.24): 16 radial silk anchor spokes shoot outward from the Spidey Face medallion
/// - Phase 2 (0.20 to 0.94): 8 concentric catenary sagging web rings weave strand-by-strand
/// - Real-Time Traveling Silk Spark at the active spinneret needle tip
/// - Luminous silk droplet joints on every completed node
/// - Celebratory harmonic energy surge ripple upon completion (0.94 -> 1.0)
class _DetailedWeavingSpiderWebLoaderPainter extends CustomPainter {
  const _DetailedWeavingSpiderWebLoaderPainter({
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
    const innerR = 34.0; // Anchored seamlessly just outside the center Spider-Man face

    const numSpokes = 16; // 16 dense spokes for rich comic density
    const numTiers = 8;  // 8 detailed inward-sagging web rings

    // ── Paints ───────────────────────────────────────────────────────
    final spokePaint = Paint()
      ..color = AppColors.neonBlue.withValues(
        alpha: (0.45 + 0.55 * progress).clamp(0.0, 1.0),
      )
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final spokeGlowPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.28 * progress)
      ..strokeWidth = 3.6
      ..style = PaintingStyle.stroke;

    final strandGlow = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.32 * progress)
      ..strokeWidth = 3.8
      ..style = PaintingStyle.stroke;

    final dropletPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // ── 1. Phase 1: Shoot 16 Radial Spokes (Progress 0.0 -> 0.24) ───
    final spokeProgress = (progress / 0.24).clamp(0.0, 1.0);
    final currentSpokeR = innerR + (maxR - innerR) * spokeProgress;

    for (int i = 0; i < numSpokes; i++) {
      final angle = (i * 2 * math.pi / numSpokes) - (math.pi / 2);
      final sx = cx + innerR * math.cos(angle);
      final sy = cy + innerR * math.sin(angle);
      final ex = cx + currentSpokeR * math.cos(angle);
      final ey = cy + currentSpokeR * math.sin(angle);

      canvas.drawLine(Offset(sx, sy), Offset(ex, ey), spokeGlowPaint);
      canvas.drawLine(Offset(sx, sy), Offset(ex, ey), spokePaint);

      // Inner anchor droplet
      canvas.drawCircle(Offset(sx, sy), 1.5, dropletPaint);

      // Outer anchor node at tips
      if (spokeProgress > 0.8) {
        canvas.drawCircle(Offset(ex, ey), 1.8, dropletPaint);
      }
    }

    // ── 2. Phase 2: Weave 8 Detailed Inward-Sagging Rings (0.20 -> 0.94) ──
    if (progress > 0.20) {
      final webProgress = ((progress - 0.20) / 0.74).clamp(0.0, 1.0);

      // Total silk segments to weave: numTiers * numSpokes = 8 * 16 = 128
      const totalSegments = numTiers * numSpokes;
      final currentSegFloat = webProgress * totalSegments;
      final currentSegIndex = currentSegFloat.floor();

      Offset? sparkTip;

      for (int tier = 0; tier < numTiers; tier++) {
        final r = innerR + 10.0 + (maxR - innerR - 16.0) * (tier / (numTiers - 1));

        final strandPaint = Paint()
          ..color = Colors.white.withValues(alpha: (0.60 + 0.40 * progress))
          ..strokeWidth = 1.3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        for (int spoke = 0; spoke < numSpokes; spoke++) {
          final segIdx = tier * numSpokes + spoke;

          if (segIdx > currentSegIndex) {
            // Segment not yet woven
            continue;
          }

          final theta1 = (spoke * 2 * math.pi / numSpokes) - (math.pi / 2);
          final nextSpoke = (spoke + 1) % numSpokes;
          final theta2 = (nextSpoke * 2 * math.pi / numSpokes) - (math.pi / 2);

          final p1 = Offset(cx + r * math.cos(theta1), cy + r * math.sin(theta1));
          final p2 = Offset(cx + r * math.cos(theta2), cy + r * math.sin(theta2));

          // Catenary sag towards center
          final midTheta = (theta1 + theta2) / 2;
          final sagR = r * 0.88;
          final ctrl = Offset(cx + sagR * math.cos(midTheta), cy + sagR * math.sin(midTheta));

          if (segIdx < currentSegIndex) {
            // Fully completed segment
            final path = Path()
              ..moveTo(p1.dx, p1.dy)
              ..quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);

            canvas.drawPath(path, strandGlow);
            canvas.drawPath(path, strandPaint);

            // Glowing joint node at spoke intersection
            canvas.drawCircle(p1, 1.7, dropletPaint);
          } else {
            // Currently actively being woven segment!
            final t = currentSegFloat - currentSegIndex;
            if (t > 0.0) {
              // Interpolate quadratic bezier up to t
              final partialPath = _extractPartialQuadBezier(p1, ctrl, p2, t);
              canvas.drawPath(partialPath, strandGlow);
              canvas.drawPath(partialPath, strandPaint);

              // Calculate active spinneret needle tip location
              final u = 1.0 - t;
              final tipX = u * u * p1.dx + 2 * u * t * ctrl.dx + t * t * p2.dx;
              final tipY = u * u * p1.dy + 2 * u * t * ctrl.dy + t * t * p2.dy;
              sparkTip = Offset(tipX, tipY);
            }
          }
        }
      }

      // Draw Glowing Spinneret Spark at active weaving tip
      if (sparkTip != null && progress < 0.98) {
        final sparkGlow = Paint()
          ..color = const Color(0xFF00FFCC)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(sparkTip, 4.0 + 1.5 * pulse, sparkGlow);
        canvas.drawCircle(sparkTip, 2.0, Paint()..color = Colors.white);
      }
    }

    // ── 3. Phase 3: Celebratory Harmonic Surge Ripple upon Completion ──
    if (progress >= 0.94) {
      final surgeProgress = ((progress - 0.94) / 0.06).clamp(0.0, 1.0);
      final surgeR = innerR + (maxR - innerR) * surgeProgress;
      final surgePaint = Paint()
        ..color = Colors.white.withValues(alpha: (1.0 - surgeProgress) * 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4;
      canvas.drawCircle(Offset(cx, cy), surgeR, surgePaint);

      final outerAura = Paint()
        ..color = AppColors.neonBlue.withValues(alpha: 0.35 + 0.20 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset(cx, cy), maxR - 2.0, outerAura);
    }
  }

  Path _extractPartialQuadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final path = Path()..moveTo(p0.dx, p0.dy);
    const steps = 10;
    final maxStep = (steps * t).ceil();

    for (int i = 1; i <= maxStep; i++) {
      final curT = math.min(t, i / steps);
      final u = 1.0 - curT;
      final x = u * u * p0.dx + 2 * u * curT * p1.dx + curT * curT * p2.dx;
      final y = u * u * p0.dy + 2 * u * curT * p1.dy + curT * curT * p2.dy;
      path.lineTo(x, y);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _DetailedWeavingSpiderWebLoaderPainter old) =>
      old.progress != progress || old.pulse != pulse;
}
