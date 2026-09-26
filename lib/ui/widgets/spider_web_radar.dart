import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

/// Animated spider-web radar widget shown in the bottom-right of the map.
/// Drawn entirely with CustomPainter — no image assets needed.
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
          painter: _WebPainter(sweepAngle: _ctrl.value * 2 * pi),
        ),
      ),
    );
  }
}

class _WebPainter extends CustomPainter {
  _WebPainter({required this.sweepAngle});
  final double sweepAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width / 2;

    final webPaint = Paint()
      ..color = AppColors.webLine.withOpacity(0.7)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = AppColors.webGlow.withOpacity(0.15)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // ── Concentric circles ─────────────────────────────────
    for (int i = 1; i <= 5; i++) {
      final r = maxR * i / 5;
      canvas.drawCircle(Offset(cx, cy), r, webPaint);
    }

    // ── Radial spokes (8) ──────────────────────────────────
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + maxR * cos(angle), cy + maxR * sin(angle)),
        webPaint,
      );
    }

    // ── Sweep glow ────────────────────────────────────────
    final sweepRect = Rect.fromCircle(
      center: Offset(cx, cy),
      radius: maxR,
    );
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweepAngle - 0.5,
        endAngle: sweepAngle,
        colors: [
          Colors.transparent,
          AppColors.neonBlue.withOpacity(0.8),
        ],
      ).createShader(sweepRect)
      ..style = PaintingStyle.fill;
    canvas.drawArc(sweepRect, sweepAngle - 0.5, 0.5, true, sweepPaint);

    // ── Outer ring highlight ───────────────────────────────
    final outerPaint = Paint()
      ..color = AppColors.neonBlue.withOpacity(0.9)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, cy), maxR, outerPaint);

    // ── Center dot ────────────────────────────────────────
    canvas.drawCircle(
      Offset(cx, cy),
      3,
      Paint()..color = AppColors.neonBlue,
    );

    // ── Sweep tip dot ─────────────────────────────────────
    final tipX = cx + (maxR - 8) * cos(sweepAngle);
    final tipY = cy + (maxR - 8) * sin(sweepAngle);
    canvas.drawCircle(
      Offset(tipX, tipY),
      4,
      Paint()
        ..color = AppColors.neonBlue
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _WebPainter old) =>
      old.sweepAngle != sweepAngle;
}
