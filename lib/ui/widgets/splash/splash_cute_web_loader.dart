import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

/// Minimal cute comic-style spider web loader that weaves & fills progressively.
class SplashCuteWebLoader extends StatelessWidget {
  const SplashCuteWebLoader({
    super.key,
    required this.progress,
    required this.pulse,
  });

  final double progress;
  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: CustomPaint(
            size: const Size(86, 86),
            painter: _MinimalCuteWebLoaderPainter(
              progress: progress,
              pulse: pulse,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildLoaderStatus(progress),
      ],
    );
  }

  Widget _buildLoaderStatus(double p) {
    String status;
    if (p < 0.35) {
      status = 'SPINNING WEBS...';
    } else if (p < 0.70) {
      status = 'SYNCING SENSORS...';
    } else if (p < 0.95) {
      status = 'GRID CONNECTED';
    } else {
      status = 'PATROL ACTIVE';
    }

    return Text(
      status,
      style: GoogleFonts.pressStart2p(
        fontSize: 7.2,
        fontWeight: FontWeight.bold,
        color: const Color(0xE0FFFFFF),
        letterSpacing: 2.2,
        shadows: [
          Shadow(
            color: AppTheme.primaryRed.withValues(alpha: 0.8),
            blurRadius: 8,
          ),
          const Shadow(
            color: Colors.black,
            offset: Offset(1, 1),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }
}

class _MinimalCuteWebLoaderPainter extends CustomPainter {
  const _MinimalCuteWebLoaderPainter({
    required this.progress,
    required this.pulse,
  });

  final double progress;
  final double pulse;

  static const int numSpokes = 8;
  static const int numTiers = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2.0;
    final cy = size.height / 2.0;
    const maxR = 36.0;
    const innerR = 7.0;

    // Glowing silk background aura
    final bgAura = Paint()
      ..color = AppTheme.accentBlue.withValues(alpha: 0.12 + 0.08 * pulse)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), maxR + 2, bgAura);

    // ── 1. Phase 1: 8 Radial Web Spokes (0.00 -> 0.25) ────────────────
    final spokeProgress = (progress / 0.25).clamp(0.0, 1.0);
    final spokeLength = innerR + (maxR - innerR) * spokeProgress;

    final spokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45 + 0.45 * spokeProgress)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final spokeGlow = Paint()
      ..color = AppTheme.accentBlue.withValues(alpha: 0.35)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = const Color(0xF0FFFFFF)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < numSpokes; i++) {
      final theta = (i * 2.0 * math.pi / numSpokes) - (math.pi / 2.0);
      final sx = cx + innerR * math.cos(theta);
      final sy = cy + innerR * math.sin(theta);
      final ex = cx + spokeLength * math.cos(theta);
      final ey = cy + spokeLength * math.sin(theta);

      canvas.drawLine(Offset(sx, sy), Offset(ex, ey), spokeGlow);
      canvas.drawLine(Offset(sx, sy), Offset(ex, ey), spokePaint);
      if (spokeProgress > 0.8) {
        canvas.drawCircle(Offset(ex, ey), 1.5, nodePaint);
      }
    }

    // ── 2. Phase 2: Weave 4 Inward-Sagging Web Rings (0.22 -> 0.94) ───
    if (progress > 0.22) {
      final ringProgress = ((progress - 0.22) / 0.72).clamp(0.0, 1.0);
      const totalSegments = numTiers * numSpokes; // 32 segments
      final currentSegFloat = ringProgress * totalSegments;
      final currentSegIndex = currentSegFloat.floor();

      Offset? sparkTip;

      for (int tier = 0; tier < numTiers; tier++) {
        final r = innerR + 6.0 + (maxR - innerR - 9.0) * (tier / (numTiers - 1));

        final strandPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.70 + 0.30 * progress)
          ..strokeWidth = 1.3
          ..style = PaintingStyle.stroke;

        final strandGlow = Paint()
          ..color = AppTheme.accentBlue.withValues(alpha: 0.32)
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke;

        for (int spoke = 0; spoke < numSpokes; spoke++) {
          final segIdx = tier * numSpokes + spoke;
          if (segIdx > currentSegIndex) continue;

          final theta1 = (spoke * 2.0 * math.pi / numSpokes) - (math.pi / 2.0);
          final nextSpoke = (spoke + 1) % numSpokes;
          final theta2 = (nextSpoke * 2.0 * math.pi / numSpokes) - (math.pi / 2.0);

          final p1 = Offset(cx + r * math.cos(theta1), cy + r * math.sin(theta1));
          final p2 = Offset(cx + r * math.cos(theta2), cy + r * math.sin(theta2));

          final midTheta = (theta1 + theta2) / 2.0;
          final sagR = r * 0.84;
          final ctrl = Offset(cx + sagR * math.cos(midTheta), cy + sagR * math.sin(midTheta));

          if (segIdx < currentSegIndex) {
            final path = Path()
              ..moveTo(p1.dx, p1.dy)
              ..quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);
            canvas.drawPath(path, strandGlow);
            canvas.drawPath(path, strandPaint);
            canvas.drawCircle(p1, 1.4, nodePaint);
          } else {
            final t = currentSegFloat - currentSegIndex;
            if (t > 0.0) {
              final partialPath = _extractPartialQuadBezier(p1, ctrl, p2, t);
              canvas.drawPath(partialPath, strandGlow);
              canvas.drawPath(partialPath, strandPaint);

              final u = 1.0 - t;
              final tipX = u * u * p1.dx + 2 * u * t * ctrl.dx + t * t * p2.dx;
              final tipY = u * u * p1.dy + 2 * u * t * ctrl.dy + t * t * p2.dy;
              sparkTip = Offset(tipX, tipY);
            }
          }
        }
      }

      // Traveling Spider Spark at active weaving tip
      if (sparkTip != null && progress < 0.98) {
        final sparkHalo = Paint()
          ..color = AppTheme.primaryRed.withValues(alpha: 0.55 + 0.35 * pulse)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(sparkTip, 3.8 + 1.2 * pulse, sparkHalo);
        canvas.drawCircle(sparkTip, 1.8, Paint()..color = Colors.white);
      }
    }

    // ── 3. Center Cute Spider Emblem ──────────────────────────────────
    final centerPulseScale = 1.0 + 0.08 * pulse;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(centerPulseScale);

    // Red spider disc
    final discPaint = Paint()
      ..color = AppTheme.primaryRed
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, 5.0, discPaint);

    final borderPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset.zero, 5.0, borderPaint);

    // Center white spider dot
    canvas.drawCircle(Offset.zero, 1.6, Paint()..color = Colors.white);

    canvas.restore();

    // ── 4. Phase 3: Completion Celebratory Ripple ─────────────────────
    if (progress >= 0.94) {
      final surgeProgress = ((progress - 0.94) / 0.06).clamp(0.0, 1.0);
      final surgeR = innerR + (maxR - innerR) * surgeProgress;
      final surgePaint = Paint()
        ..color = Colors.white.withValues(alpha: (1.0 - surgeProgress) * 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawCircle(Offset(cx, cy), surgeR, surgePaint);
    }
  }

  Path _extractPartialQuadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final path = Path()..moveTo(p0.dx, p0.dy);
    const steps = 8;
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
  bool shouldRepaint(covariant _MinimalCuteWebLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}
