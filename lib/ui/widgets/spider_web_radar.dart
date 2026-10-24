import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Animated spider-web mesh radar widget shown on the map.
/// Built with authentic Spider-Man web-mesh polygon catenary lattice strands
/// (not plain circles) with 2D comic crosshairs and live sweeping radar.
class SpiderWebRadar extends StatefulWidget {
  const SpiderWebRadar({super.key, this.size = 110});

  final double size;

  @override
  State<SpiderWebRadar> createState() => _SpiderWebRadarState();
}

class _SpiderWebRadarState extends State<SpiderWebRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: _WebMeshRadarPainter(sweepAngle: _ctrl.value * 2 * pi),
        ),
      ),
    );
  }
}

class _WebMeshRadarPainter extends CustomPainter {
  _WebMeshRadarPainter({required this.sweepAngle});
  final double sweepAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = (size.width / 2) - 2;

    // Paints
    final webPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final redCrosshairPaint = Paint()
      ..color = AppColors.spiderRed.withValues(alpha: 0.8)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final outerRimPaint = Paint()
      ..color = AppColors.spiderRed
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // ── 1. Spider-Man Web Mesh Lattice Strands (12-Spoke Catenary Arcs) ──
    const int spokeCount = 12;
    const int webTiers = 5;

    // Outer polygon rim
    final outerMeshPath = Path();
    for (int j = 0; j <= spokeCount; j++) {
      final angle = j * (2 * pi / spokeCount);
      final px = cx + maxR * cos(angle);
      final py = cy + maxR * sin(angle);
      if (j == 0) {
        outerMeshPath.moveTo(px, py);
      } else {
        final prevAngle = (j - 1) * (2 * pi / spokeCount);
        final midAngle = (prevAngle + angle) / 2;
        final ctrlX = cx + (maxR * 0.94) * cos(midAngle);
        final ctrlY = cy + (maxR * 0.94) * sin(midAngle);
        outerMeshPath.quadraticBezierTo(ctrlX, ctrlY, px, py);
      }
    }
    canvas.drawPath(outerMeshPath, outerRimPaint);

    // Inner concentric catenary mesh rings
    for (int i = 1; i < webTiers; i++) {
      final r = maxR * (i / webTiers);
      final ringPath = Path();

      for (int j = 0; j <= spokeCount; j++) {
        final angle = j * (2 * pi / spokeCount);
        final px = cx + r * cos(angle);
        final py = cy + r * sin(angle);

        if (j == 0) {
          ringPath.moveTo(px, py);
        } else {
          final prevAngle = (j - 1) * (2 * pi / spokeCount);
          final midAngle = (prevAngle + angle) / 2;
          final sagR = r * 0.91; // Realistic inward silk web tension sag
          final ctrlX = cx + sagR * cos(midAngle);
          final ctrlY = cy + sagR * sin(midAngle);
          ringPath.quadraticBezierTo(ctrlX, ctrlY, px, py);
        }
      }
      canvas.drawPath(ringPath, webPaint);
    }

    // ── 2. Radial Spokes (Connecting center to outer rim) ─────────────
    for (int j = 0; j < spokeCount; j++) {
      final angle = j * (2 * pi / spokeCount);
      final isCardinal = j % 3 == 0; // Crosshair spokes
      final spokePaint = isCardinal ? redCrosshairPaint : webPaint;

      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + maxR * cos(angle), cy + maxR * sin(angle)),
        spokePaint,
      );

      // Micro web knots at spoke intersections
      for (int i = 1; i <= webTiers; i++) {
        final r = maxR * (i / webTiers);
        canvas.drawCircle(
          Offset(cx + r * cos(angle), cy + r * sin(angle)),
          0.9,
          Paint()..color = Colors.white,
        );
      }
    }

    // ── 3. Radar Sweep Sector ─────────────────────────────────────────
    final sweepRect = Rect.fromCircle(center: Offset(cx, cy), radius: maxR);
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweepAngle - 0.55,
        endAngle: sweepAngle,
        colors: [
          Colors.transparent,
          AppColors.spiderRed.withValues(alpha: 0.35),
        ],
      ).createShader(sweepRect)
      ..style = PaintingStyle.fill;
    canvas.drawArc(sweepRect, sweepAngle - 0.55, 0.55, true, sweepPaint);

    // Sweep leading edge line
    final sweepEdgePaint = Paint()
      ..color = AppColors.spiderRed
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + maxR * cos(sweepAngle), cy + maxR * sin(sweepAngle)),
      sweepEdgePaint,
    );

    // Center Spider Red core dot
    canvas.drawCircle(Offset(cx, cy), 3.5, Paint()..color = AppColors.spiderRed);
    canvas.drawCircle(Offset(cx, cy), 1.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _WebMeshRadarPainter old) =>
      old.sweepAngle != sweepAngle;
}
