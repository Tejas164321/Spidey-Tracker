import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Full-screen interactive modal dialog displaying a shot image wrapped inside
/// an ultra-detailed vintage Spider-Man comic frame with rich perimeter silk threads,
/// spider-web veins, random silk strings, halftone newsprint, and Daily Bugle masthead.
class VintageComicPhotoPreviewDialog extends StatelessWidget {
  const VintageComicPhotoPreviewDialog({
    super.key,
    required this.imageUrl,
    required this.nickname,
    required this.headline,
    required this.createdAt,
    this.remainingDuration,
  });

  final String imageUrl;
  final String nickname;
  final String headline;
  final DateTime createdAt;
  final Duration? remainingDuration;

  static Future<void> show(
    BuildContext context, {
    required String imageUrl,
    required String nickname,
    required String headline,
    required DateTime createdAt,
    Duration? remainingDuration,
  }) {
    HapticFeedback.heavyImpact();
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.90),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => VintageComicPhotoPreviewDialog(
        imageUrl: imageUrl,
        nickname: nickname,
        headline: headline,
        createdAt: createdAt,
        remainingDuration: remainingDuration,
      ),
      transitionBuilder: (context, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: FadeTransition(opacity: anim, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxW = math.min(media.size.width - 20, 440.0);
    final maxH = math.min(media.size.height - 48, 700.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Container(
          width: maxW,
          constraints: BoxConstraints(maxHeight: maxH),
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Top Bar: Title & Cut / Close Button ──────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('🕷️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          'DAILY BUGLE ARCHIVES',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 7.5,
                            color: AppColors.goldenYellow,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.spiderRed,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black,
                              offset: Offset(2, 2),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('✖', style: TextStyle(color: Colors.white, fontSize: 11)),
                            const SizedBox(width: 4),
                            Text(
                              'CUT',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 6.5,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Ultra-Detailed Vintage Comic Frame Wrapper ───────────
              Flexible(
                child: VintageComicPhotoFrame(
                  imageUrl: imageUrl,
                  nickname: nickname,
                  headline: headline,
                  createdAt: createdAt,
                  remainingDuration: remainingDuration,
                ),
              ),
              const SizedBox(height: 10),

              // ── Bottom Return Button ─────────────────────────────────
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131826),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.neonBlue, width: 1.6),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🕸️', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 8),
                      Text(
                        'RETURN TO SPIDER-RADAR',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 7.0,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A highly detailed vintage comic Spider-Man photo frame component.
/// Features authentic multi-layered perimeter silk threads, corner web nests,
/// sagging catenary strings with micro droplets, newsprint halftone texture,
/// and Daily Bugle vintage headline masthead.
class VintageComicPhotoFrame extends StatelessWidget {
  const VintageComicPhotoFrame({
    super.key,
    required this.imageUrl,
    required this.nickname,
    required this.headline,
    required this.createdAt,
    this.remainingDuration,
    this.interactive = false,
  });

  final String imageUrl;
  final String nickname;
  final String headline;
  final DateTime createdAt;
  final Duration? remainingDuration;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final cleanHeadline = headline.trim().isEmpty
        ? 'DAILY BUGLE EXCLUSIVE SCOOP'
        : headline.trim();

    final photoContent = CustomPaint(
      foregroundPainter: _UltraDetailedSpideyWebFramePainter(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF4EAD4), // Aged vintage comic paper
          border: Border.all(color: Colors.black, width: 3.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.black87,
              offset: Offset(4, 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── 1. Daily Bugle Vintage Masthead Header ─────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              color: const Color(0xFFE52521), // Bold Marvel Red
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ISSUE #1962 • 12¢',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 5.5,
                          color: const Color(0xFFFFD54F),
                        ),
                      ),
                      Text(
                        'AUTHENTICATED MULTIVERSE SCOOP',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 5.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🕷️', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        'THE DAILY BUGLE',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 10.5,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('📸', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            // Black divider bar
            Container(height: 2.2, color: Colors.black),

            // ── 2. The Photo with Inset Framing ────────────────────────
            Container(
              color: const Color(0xFF0B101D),
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  // Photo Inset
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                      placeholder: (_, __) => Container(
                        height: 220,
                        color: const Color(0xFF0F172A),
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          color: AppColors.goldenYellow,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        height: 180,
                        color: const Color(0xFF0F172A),
                        alignment: Alignment.center,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, color: AppColors.spiderRed, size: 40),
                            SizedBox(height: 8),
                            Text(
                              'EVIDENCE RETRIEVAL OFFLINE',
                              style: TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Top-Right Rubber Stamp: "VERIFIED"
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Transform.rotate(
                      angle: -0.15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xD9FF1744),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          'VERIFIED SIGHTING',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 5.5,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Black divider bar
            Container(height: 2.0, color: Colors.black),

            // ── 3. Vintage Newsprint Caption Plaque ────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              color: const Color(0xFFF7F2E7), // Vintage newsprint cream
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Headline
                  Text(
                    cleanHeadline.toUpperCase(),
                    style: GoogleFonts.pressStart2p(
                      fontSize: 8.5,
                      color: const Color(0xFF111827),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Metadata row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'OPERATIVE: $nickname',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6.0,
                            color: AppColors.spiderRed,
                            height: 1.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatRemaining(remainingDuration),
                        style: GoogleFonts.pressStart2p(
                          fontSize: 5.8,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (interactive) {
      return GestureDetector(
        onTap: () {
          VintageComicPhotoPreviewDialog.show(
            context,
            imageUrl: imageUrl,
            nickname: nickname,
            headline: headline,
            createdAt: createdAt,
            remainingDuration: remainingDuration,
          );
        },
        child: photoContent,
      );
    }

    return photoContent;
  }

  String _formatRemaining(Duration? d) {
    if (d == null) return 'VANISHES IN 3H';
    if (d.isNegative || d.inSeconds <= 0) return 'EXPIRED';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return 'VANISHES: ${h}h ${m}m';
  }
}

/// Ultra-Detailed Foreground Painter that renders intricate Spider-Man web strings:
/// 1. Continuous perimeter sagging silk threads wrapping all 4 frame borders
/// 2. 4 massive corner web nests with 5 radiating spokes and 4 catenary loop rings
/// 3. Cross-corner tension filaments with micro-droplets and web intersection nodes
/// 4. Corner spider-emblem bronze disc rivets
class _UltraDetailedSpideyWebFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Silk paints
    final thickSilk = Paint()
      ..color = const Color(0xF2FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final fineSilk = Paint()
      ..color = const Color(0xD9FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final webShadow = Paint()
      ..color = const Color(0x99000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final dropletPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // ── 1. Continuous Perimeter Silk Border Threads with Catenary Sags ──
    // Top border silk thread
    _drawBorderSagString(canvas, const Offset(16, 3), Offset(w - 16, 3), 4.0, thickSilk, webShadow);
    _drawBorderSagString(canvas, const Offset(28, 5), Offset(w - 28, 5), 2.5, fineSilk, webShadow);

    // Bottom border silk thread
    _drawBorderSagString(canvas, Offset(16, h - 3), Offset(w - 16, h - 3), -4.0, thickSilk, webShadow);
    _drawBorderSagString(canvas, Offset(28, h - 5), Offset(w - 28, h - 5), -2.5, fineSilk, webShadow);

    // Left border silk thread
    _drawVerticalSagString(canvas, const Offset(3, 20), Offset(3, h - 20), 4.0, thickSilk, webShadow);
    _drawVerticalSagString(canvas, const Offset(5, 34), Offset(5, h - 34), 2.5, fineSilk, webShadow);

    // Right border silk thread
    _drawVerticalSagString(canvas, Offset(w - 3, 20), Offset(w - 3, h - 20), -4.0, thickSilk, webShadow);
    _drawVerticalSagString(canvas, Offset(w - 5, 34), Offset(w - 5, h - 34), -2.5, fineSilk, webShadow);

    // ── 2. Intricate 4-Corner Spider-Web Nests ─────────────────────────
    const cornerReach = 72.0;
    _drawIntricateCornerWeb(canvas, const Offset(0, 0), 1, 1, cornerReach, thickSilk, fineSilk, webShadow);
    _drawIntricateCornerWeb(canvas, Offset(w, 0), -1, 1, cornerReach, thickSilk, fineSilk, webShadow);
    _drawIntricateCornerWeb(canvas, Offset(0, h), 1, -1, cornerReach + 6.0, thickSilk, fineSilk, webShadow);
    _drawIntricateCornerWeb(canvas, Offset(w, h), -1, -1, cornerReach + 6.0, thickSilk, fineSilk, webShadow);

    // ── 3. Crossing Diagonal Silk Filaments with Micro-Droplets ────────
    // Thread 1: Upper-left corner cross-wrap
    _drawSaggingSilkString(canvas, Offset(0, h * 0.14), Offset(w * 0.26, 0), -6.0, thickSilk, webShadow);
    _drawSaggingSilkString(canvas, Offset(0, h * 0.22), Offset(w * 0.16, 0), -4.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.08, h * 0.08), 2.0, dropletPaint);

    // Thread 2: Upper-right corner cross-wrap
    _drawSaggingSilkString(canvas, Offset(w, h * 0.14), Offset(w * 0.74, 0), -6.0, thickSilk, webShadow);
    _drawSaggingSilkString(canvas, Offset(w, h * 0.22), Offset(w * 0.84, 0), -4.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.92, h * 0.08), 2.0, dropletPaint);

    // Thread 3: Lower-left corner cross-wrap
    _drawSaggingSilkString(canvas, Offset(0, h * 0.86), Offset(w * 0.28, h), 6.0, thickSilk, webShadow);
    _drawSaggingSilkString(canvas, Offset(0, h * 0.78), Offset(w * 0.18, h), 4.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.09, h * 0.91), 2.2, dropletPaint);

    // Thread 4: Lower-right corner cross-wrap
    _drawSaggingSilkString(canvas, Offset(w, h * 0.86), Offset(w * 0.72, h), 6.0, thickSilk, webShadow);
    _drawSaggingSilkString(canvas, Offset(w, h * 0.78), Offset(w * 0.82, h), 4.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.91, h * 0.91), 2.2, dropletPaint);

    // Tension thread with droplets along mid-left and mid-right edges
    _drawSaggingSilkString(canvas, Offset(3, h * 0.44), Offset(w * 0.10, h * 0.52), 5.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.05, h * 0.48), 1.8, dropletPaint);

    _drawSaggingSilkString(canvas, Offset(w - 3, h * 0.42), Offset(w * 0.90, h * 0.50), -5.0, fineSilk, webShadow);
    canvas.drawCircle(Offset(w * 0.95, h * 0.46), 1.8, dropletPaint);

    // ── 4. Corner Spider Emblem Rivets ────────────────────────────────
    _drawCornerSpiderDisc(canvas, const Offset(12, 12));
    _drawCornerSpiderDisc(canvas, Offset(w - 12, 12));
    _drawCornerSpiderDisc(canvas, Offset(12, h - 12));
    _drawCornerSpiderDisc(canvas, Offset(w - 12, h - 12));
  }

  void _drawIntricateCornerWeb(
    Canvas canvas,
    Offset origin,
    double dx,
    double dy,
    double radius,
    Paint thickPaint,
    Paint finePaint,
    Paint shadowPaint,
  ) {
    // 5 radial spokes
    final angles = [0.0, 0.22, 0.46, 0.70, 0.92, 1.0];
    final List<Offset> spokes = [];

    for (final t in angles) {
      final rad = t * (math.pi / 2);
      final spoke = origin + Offset(dx * radius * math.cos(rad), dy * radius * math.sin(rad));
      spokes.add(spoke);
      canvas.drawLine(origin + const Offset(1, 1), spoke + const Offset(1, 1), shadowPaint);
      canvas.drawLine(origin, spoke, finePaint);
    }

    // 4 concentric catenary web loops connecting spokes
    final loopTiers = [0.28, 0.50, 0.72, 0.92];
    for (int tIdx = 0; tIdx < loopTiers.length; tIdx++) {
      final rRatio = loopTiers[tIdx];
      final r = radius * rRatio;
      final loopPath = Path();

      for (int i = 0; i < spokes.length - 1; i++) {
        final rad1 = angles[i] * (math.pi / 2);
        final rad2 = angles[i + 1] * (math.pi / 2);

        final p1 = origin + Offset(dx * r * math.cos(rad1), dy * r * math.sin(rad1));
        final p2 = origin + Offset(dx * r * math.cos(rad2), dy * r * math.sin(rad2));

        final midRad = (rad1 + rad2) / 2;
        final sagR = r * 0.85; // Catenary sag towards corner origin
        final ctrl = origin + Offset(dx * sagR * math.cos(midRad), dy * sagR * math.sin(midRad));

        if (i == 0) {
          loopPath.moveTo(p1.dx, p1.dy);
        }
        loopPath.quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);

        // Silk knot node
        canvas.drawCircle(p1, 1.6, Paint()..color = Colors.white);
      }

      canvas.drawPath(loopPath.shift(const Offset(1, 1)), shadowPaint);
      canvas.drawPath(loopPath, tIdx % 2 == 0 ? thickPaint : finePaint);
    }
  }

  void _drawBorderSagString(
    Canvas canvas,
    Offset start,
    Offset end,
    double sag,
    Paint linePaint,
    Paint shadowPaint,
  ) {
    final midX = (start.dx + end.dx) / 2;
    final midY = (start.dy + end.dy) / 2 + sag;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(midX, midY, end.dx, end.dy);

    canvas.drawPath(path.shift(const Offset(1, 1)), shadowPaint);
    canvas.drawPath(path, linePaint);
  }

  void _drawVerticalSagString(
    Canvas canvas,
    Offset start,
    Offset end,
    double sag,
    Paint linePaint,
    Paint shadowPaint,
  ) {
    final midX = (start.dx + end.dx) / 2 + sag;
    final midY = (start.dy + end.dy) / 2;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(midX, midY, end.dx, end.dy);

    canvas.drawPath(path.shift(const Offset(1, 1)), shadowPaint);
    canvas.drawPath(path, linePaint);
  }

  void _drawSaggingSilkString(
    Canvas canvas,
    Offset start,
    Offset end,
    double sag,
    Paint linePaint,
    Paint shadowPaint,
  ) {
    final midX = (start.dx + end.dx) / 2;
    final midY = (start.dy + end.dy) / 2 + sag;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(midX, midY, end.dx, end.dy);

    canvas.drawPath(path.shift(const Offset(1, 1)), shadowPaint);
    canvas.drawPath(path, linePaint);
  }

  void _drawCornerSpiderDisc(Canvas canvas, Offset center) {
    // 2D Comic black shadow
    canvas.drawCircle(center + const Offset(1.5, 1.5), 5.0, Paint()..color = Colors.black);
    // Outer red disc
    canvas.drawCircle(center, 5.0, Paint()..color = const Color(0xFFE52521));
    // Gold comic bezel
    canvas.drawCircle(
      center,
      5.0,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Center white core
    canvas.drawCircle(center, 1.8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
