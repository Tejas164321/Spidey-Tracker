import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Highly detailed braided spider-silk thread:
/// - Tensile core white silk with outline definition
/// - Double-helix intertwined micro-strands
/// - Viscous silk droplets with specular glints
/// - Soft ethereal neon aura
class SplashWebThread extends StatelessWidget {
  const SplashWebThread({
    super.key,
    required this.height,
    required this.threadWidth,
    required this.swingPhase,
  });

  final double height;
  final double threadWidth;
  final double swingPhase;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: threadWidth,
      height: height,
      child: CustomPaint(
        painter: _DetailedWebThreadPainter(
          height: height,
          threadWidth: threadWidth,
          swingPhase: swingPhase,
        ),
      ),
    );
  }
}

class _DetailedWebThreadPainter extends CustomPainter {
  const _DetailedWebThreadPainter({
    required this.height,
    required this.threadWidth,
    required this.swingPhase,
  });

  final double height;
  final double threadWidth;
  final double swingPhase;

  @override
  void paint(Canvas canvas, Size size) {
    if (height <= 1) return;

    final cx = threadWidth / 2.0;

    final glowPaint = Paint()
      ..color = AppTheme.accentBlue.withValues(alpha: 0.32)
      ..strokeWidth = math.max(threadWidth * 2.8, 4.0)
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    final coreWhiteSilk = Paint()
      ..color = Colors.white
      ..strokeWidth = math.max(threadWidth * 0.95, 2.0)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final braidedStrandA = Paint()
      ..color = const Color(0xE8F4FFFF) // soft pearlescent ice-blue
      ..strokeWidth = math.max(threadWidth * 0.45, 1.1)
      ..style = PaintingStyle.stroke;

    final braidedStrandB = Paint()
      ..color = const Color(0xB880D8FF) // cyan silk highlight
      ..strokeWidth = math.max(threadWidth * 0.45, 1.1)
      ..style = PaintingStyle.stroke;

    final dropletPaint = Paint()
      ..color = const Color(0xF5FFFFFF)
      ..style = PaintingStyle.fill;

    final dropletAura = Paint()
      ..color = const Color(0x6500BFFF)
      ..style = PaintingStyle.fill;

    final dropletSpecular = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Subtle sinusoidal micro-sway wave along thread
    double waveOffset(double y) {
      final ratio = (y / height).clamp(0.0, 1.0);
      return math.sin(ratio * math.pi) *
          math.sin(swingPhase * math.pi * 2.0) *
          1.8;
    }

    final corePath = Path()..moveTo(cx + waveOffset(0), 0);
    const step = 4.0;
    for (double y = step; y <= height; y += step) {
      corePath.lineTo(cx + waveOffset(y), y);
    }

    // Outer glow
    canvas.drawPath(corePath, glowPaint);

    // Braided helical strands
    final strandPathA = Path()..moveTo(cx + waveOffset(0), 0);
    final strandPathB = Path()..moveTo(cx + waveOffset(0), 0);
    for (double y = 2.0; y <= height; y += 3.0) {
      final weave = math.sin(y * 0.32) * 1.5;
      final base = cx + waveOffset(y);
      strandPathA.lineTo(base + weave, y);
      strandPathB.lineTo(base - weave, y);
    }
    canvas.drawPath(strandPathA, braidedStrandA);
    canvas.drawPath(strandPathB, braidedStrandB);

    // Core tensile thread
    canvas.drawPath(corePath, coreWhiteSilk);

    // Viscous droplets with specular highlights
    for (double y = 18.0; y < height - 10; y += 22.0) {
      final dropX = cx + waveOffset(y);
      canvas.drawCircle(Offset(dropX, y), 3.4, dropletAura);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(dropX, y), width: 3.4, height: 4.5),
        dropletPaint,
      );
      canvas.drawCircle(Offset(dropX - 0.7, y - 0.9), 0.8, dropletSpecular);
    }

    // Bottom attachment wrap knot where thread meets sprite
    final botY = height - 2.0;
    final botX = cx + waveOffset(botY);
    canvas.drawCircle(Offset(botX, botY), 3.0, dropletAura);
    canvas.drawCircle(Offset(botX, botY), 2.0, dropletPaint);

    // ── Ceiling Web Splat Anchor (Web shot onto ceiling where rope adheres) ──
    final anchorX = cx + waveOffset(0);
    const anchorY = 0.0;

    final splatGlow = Paint()
      ..color = AppTheme.accentBlue.withValues(alpha: 0.35)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final splatSilk = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final splatThinSilk = Paint()
      ..color = const Color(0xD0E1F5FE)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Radial web splat fibers shooting outward from ceiling anchor point
    const splatSpokes = [
      Offset(-34, 0),
      Offset(-26, 3),
      Offset(-18, 7),
      Offset(-9, 10),
      Offset(0, 11),
      Offset(9, 10),
      Offset(18, 7),
      Offset(26, 3),
      Offset(34, 0),
    ];

    for (final spoke in splatSpokes) {
      final target = Offset(anchorX + spoke.dx, anchorY + spoke.dy);
      canvas.drawLine(Offset(anchorX, anchorY), target, splatGlow);
      canvas.drawLine(Offset(anchorX, anchorY), target, splatSilk);
    }

    // Interconnecting web arcs (mini web weave on ceiling)
    void drawWebArc(double radiusFraction) {
      final arcPath = Path();
      for (int i = 0; i < splatSpokes.length; i++) {
        final pt = Offset(
          anchorX + splatSpokes[i].dx * radiusFraction,
          anchorY + splatSpokes[i].dy * radiusFraction,
        );
        if (i == 0) {
          arcPath.moveTo(pt.dx, pt.dy);
        } else {
          final prevPt = Offset(
            anchorX + splatSpokes[i - 1].dx * radiusFraction,
            anchorY + splatSpokes[i - 1].dy * radiusFraction,
          );
          final midX = (prevPt.dx + pt.dx) / 2;
          final midY = (prevPt.dy + pt.dy) / 2 + 1.2;
          arcPath.quadraticBezierTo(midX, midY, pt.dx, pt.dy);
        }
      }
      canvas.drawPath(arcPath, splatGlow);
      canvas.drawPath(arcPath, splatThinSilk);
    }

    drawWebArc(0.45);
    drawWebArc(0.85);

    // Core adhesive silk knot at ceiling attachment point
    canvas.drawCircle(Offset(anchorX, anchorY), 5.5, dropletAura);
    canvas.drawCircle(Offset(anchorX, anchorY), 3.2, dropletPaint);
    canvas.drawCircle(Offset(anchorX - 0.8, anchorY + 0.6), 1.1, dropletSpecular);
  }

  @override
  bool shouldRepaint(covariant _DetailedWebThreadPainter oldDelegate) =>
      oldDelegate.height != height ||
      oldDelegate.threadWidth != threadWidth ||
      oldDelegate.swingPhase != swingPhase;
}
