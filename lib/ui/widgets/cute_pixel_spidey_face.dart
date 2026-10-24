import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// 100% 2D Comic Book / Pixel-art Spider-Man face widget featuring:
/// - Pure flat 2D comic art style (NO glossy shines, NO gradients, NO blurry glows)
/// - Iconic sharp angular Marvel comic eye lenses with bold black ink frames
/// - Pure white eye lenses with classic black comic web lattice
/// - Natural animated eye-blinking effect
class CutePixelSpideyFace extends StatefulWidget {
  const CutePixelSpideyFace({
    super.key,
    this.size = 40.0,
    this.showGlow = false,
    this.onTap,
  });

  final double size;
  final bool showGlow;
  final VoidCallback? onTap;

  @override
  State<CutePixelSpideyFace> createState() => _CutePixelSpideyFaceState();
}

class _CutePixelSpideyFaceState extends State<CutePixelSpideyFace>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blinkCtrl;
  bool _isWinking = false;

  @override
  void initState() {
    super.initState();
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    final nextDelay = 2200 + Random().nextInt(3000);
    Future.delayed(Duration(milliseconds: nextDelay), () {
      if (!mounted) return;
      _triggerBlink();
    });
  }

  void _triggerBlink({bool isWink = false}) {
    if (!mounted) return;
    _isWinking = isWink;
    _blinkCtrl.forward().then((_) {
      if (!mounted) return;
      _blinkCtrl.reverse().then((_) {
        _isWinking = false;
        _scheduleNextBlink();
      });
    });
  }

  @override
  void dispose() {
    _blinkCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onTap?.call();
    _triggerBlink(isWink: Random().nextBool());
  }

  @override
  Widget build(BuildContext context) {
    final face = AnimatedBuilder(
      animation: _blinkCtrl,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _Iconic2DComicSpideyFacePainter(
              blinkValue: _blinkCtrl.value,
              isWinking: _isWinking,
            ),
          ),
        );
      },
    );

    if (widget.onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: face,
      );
    }
    return face;
  }
}

/// 100% 2D Comic Book / Pixel Spider-Man face painter
class _Iconic2DComicSpideyFacePainter extends CustomPainter {
  const _Iconic2DComicSpideyFacePainter({
    required this.blinkValue,
    required this.isWinking,
  });

  final double blinkValue;
  final bool isWinking;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Authentic vibrant Spider-Man Red
    final suitRed = Paint()
      ..color = AppColors.spiderRed
      ..style = PaintingStyle.fill;

    // Flat 2D dark red cell-shadow tone (comic shadow, no blur)
    final suitDarkRedShadow = Paint()
      ..color = const Color(0xFFAC1212)
      ..style = PaintingStyle.fill;

    // Bold comic black ink contour
    final inkBorder = Paint()
      ..color = Colors.black
      ..strokeWidth = w * 0.065
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Crisp black comic web lattice lines
    final webLine = Paint()
      ..color = Colors.black
      ..strokeWidth = w * 0.03
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Solid pure white eye lenses (NO gloss/shine)
    final eyeWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Bold black comic ink eye frame
    final eyeBoldRim = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // ── 1. Mask Contour (Authentic rounded chibi comic mask) ───────────
    final maskPath = Path()
      ..moveTo(cx, h * 0.04)
      ..cubicTo(w * 0.94, h * 0.06, w * 0.98, h * 0.62, cx + w * 0.28, h * 0.88)
      ..cubicTo(cx + w * 0.16, h * 0.97, cx - w * 0.16, h * 0.97, cx - w * 0.28, h * 0.88)
      ..cubicTo(w * 0.02, h * 0.62, w * 0.06, h * 0.06, cx, h * 0.04)
      ..close();

    // Fill vibrant comic red base
    canvas.drawPath(maskPath, suitRed);

    // 2D Flat comic jawline shadow (crisp cell-shading cut, no gradients)
    canvas.save();
    canvas.clipPath(maskPath);
    final shadowPath = Path()
      ..moveTo(0, h * 0.72)
      ..lineTo(w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(shadowPath, suitDarkRedShadow);
    canvas.restore();

    // Bold black ink border
    canvas.drawPath(maskPath, inkBorder);

    // ── 2. Spiderweb Lattice on Mask (Crisp Black Comic Inks) ──────────
    // Center vertical web spine
    canvas.drawLine(Offset(cx, h * 0.06), Offset(cx, h * 0.95), webLine);

    // 8 Spiderweb spokes radiating outward from the nose bridge
    final spokeTargets = [
      Offset(w * 0.22, h * 0.12),
      Offset(w * 0.78, h * 0.12),
      Offset(w * 0.08, h * 0.35),
      Offset(w * 0.92, h * 0.35),
      Offset(w * 0.08, h * 0.65),
      Offset(w * 0.92, h * 0.65),
      Offset(w * 0.24, h * 0.88),
      Offset(w * 0.76, h * 0.88),
    ];
    for (final target in spokeTargets) {
      canvas.drawLine(Offset(cx, cy), target, webLine);
    }

    // Concentric web arches
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.38, height: h * 0.36),
      webLine,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.68, height: h * 0.66),
      webLine,
    );

    // ── 3. PROPER ICONIC SPIDER-MAN 2D COMIC EYES ─────────────────────
    final ew = w * 0.23;
    final eh = h * 0.28;
    final eyeY = cy - h * 0.02;

    final leftBlink = blinkValue;
    final rightBlink = isWinking ? 0.0 : blinkValue;

    // ── LEFT EYE (Viewer's Left) ───────────────────────────────────────
    canvas.save();
    canvas.translate(cx - w * 0.23, eyeY);
    final leftScaleY = (1.0 - leftBlink * 0.92).clamp(0.10, 1.0);
    canvas.scale(1.0, leftScaleY);

    if (leftBlink > 0.82) {
      // 2D Flat comic squint line ( > )
      final squint = Path()
        ..moveTo(-ew * 1.05, -eh * 0.3)
        ..lineTo(0, eh * 0.25)
        ..lineTo(ew * 0.85, 0);
      canvas.drawPath(squint, eyeBoldRim);
    } else {
      // PROPER SHARP ANGULAR SPIDER-MAN EYE CONTOUR
      final leftEyePath = Path()
        ..moveTo(-ew * 1.08, -eh * 0.90) // Swept high outer comic peak
        ..quadraticBezierTo(-ew * 0.1, -eh * 0.50, ew * 0.85, eh * 0.10) // Slanted brow ridge
        ..cubicTo(ew * 0.35, eh * 0.95, -ew * 0.55, eh * 0.80, -ew * 1.08, -eh * 0.90) // Bottom scoop
        ..close();

      // Solid flat white fill (NO specular circles, NO shine)
      canvas.drawPath(leftEyePath, eyeWhite);
      // Bold black comic ink contour
      canvas.drawPath(leftEyePath, eyeBoldRim);
    }
    canvas.restore();

    // ── RIGHT EYE (Viewer's Right, Mirrored) ───────────────────────────
    canvas.save();
    canvas.translate(cx + w * 0.23, eyeY);
    final rightScaleY = (1.0 - rightBlink * 0.92).clamp(0.10, 1.0);
    canvas.scale(1.0, rightScaleY);

    if (rightBlink > 0.82) {
      final squint = Path()
        ..moveTo(ew * 1.05, -eh * 0.3)
        ..lineTo(0, eh * 0.25)
        ..lineTo(-ew * 0.85, 0);
      canvas.drawPath(squint, eyeBoldRim);
    } else {
      final rightEyePath = Path()
        ..moveTo(ew * 1.08, -eh * 0.90) // Swept high outer comic peak
        ..quadraticBezierTo(ew * 0.1, -eh * 0.50, -ew * 0.85, eh * 0.10) // Slanted brow ridge
        ..cubicTo(-ew * 0.35, eh * 0.95, ew * 0.55, eh * 0.80, ew * 1.08, -eh * 0.90) // Bottom scoop
        ..close();

      canvas.drawPath(rightEyePath, eyeWhite);
      canvas.drawPath(rightEyePath, eyeBoldRim);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Iconic2DComicSpideyFacePainter oldDelegate) =>
      oldDelegate.blinkValue != blinkValue || oldDelegate.isWinking != isWinking;
}
