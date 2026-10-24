import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// 100% Authentic Retro Pixel-Art Chibi Spider-Man Face:
/// - True stepped pixel-grid construction (NO blurry vectors or bezier curves)
/// - Adorable chubby chibi cheeks with cute kawaii pink blush pixels
/// - BIG, shiny, expressive cute pixel eyes with white catchlight sparkles
/// - Natural animated eye-blinking and playful happy winking
class CutePixelSpideyFace extends StatefulWidget {
  const CutePixelSpideyFace({
    super.key,
    this.size = 44.0,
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
      duration: const Duration(milliseconds: 180),
    );

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    final nextDelay = 2000 + Random().nextInt(2800);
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
            painter: _CuteChibiPixelSpideyPainter(
              blinkValue: _blinkCtrl.value,
              isWinking: _isWinking,
              showGlow: widget.showGlow,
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

/// Precise 21x19 Pixel-Art Chibi Spider-Man Face Painter
class _CuteChibiPixelSpideyPainter extends CustomPainter {
  const _CuteChibiPixelSpideyPainter({
    required this.blinkValue,
    required this.isWinking,
    required this.showGlow,
  });

  final double blinkValue;
  final bool isWinking;
  final bool showGlow;

  static const int gridWidth = 21;
  static const int gridHeight = 19;

  // Pixel Color Palette
  static const Color cBlack = Color(0xFF0F0F14);        // Crisp 8-bit black ink
  static const Color cSuitRed = Color(0xFFE51924);      // Vibrant hero crimson red
  static const Color cShadowRed = Color(0xFFA70D15);    // 3D lower jaw shadow red
  static const Color cEyeWhite = Color(0xFFFFFFFF);     // Pure white eye lens
  static const Color cEyeSparkle = Color(0xFFFFFFFF);   // Catchlight sparkle
  static const Color cEyeIceBlue = Color(0xFFD4EFFF);   // Soft ice-blue eye depth
  static const Color cBlushPink = Color(0xFFFF5277);    // Cute kawaii cheek blush
  static const Color cWebLine = Color(0xFF1E1E26);      // Dark web lattice

  @override
  void paint(Canvas canvas, Size size) {
    final pixelSize = (size.width / gridWidth);
    final offsetY = (size.height - (gridHeight * pixelSize)) / 2;

    final leftBlink = blinkValue > 0.45;
    final rightBlink = (isWinking || blinkValue > 0.45);

    final pBlack = Paint()..color = cBlack;
    final pSuitRed = Paint()..color = cSuitRed;
    final pShadowRed = Paint()..color = cShadowRed;
    final pEyeWhite = Paint()..color = cEyeWhite;
    final pEyeSparkle = Paint()..color = cEyeSparkle;
    final pEyeIceBlue = Paint()..color = cEyeIceBlue;
    final pBlushPink = Paint()..color = cBlushPink;
    final pWebLine = Paint()..color = cWebLine;

    // Optional subtle soft neon glow behind head
    if (showGlow) {
      final glowPaint = Paint()
        ..color = AppColors.neonBlue.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width * 0.45,
        glowPaint,
      );
    }

    void drawPixel(int x, int y, Paint paint) {
      canvas.drawRect(
        Rect.fromLTWH(
          x * pixelSize,
          offsetY + (y * pixelSize),
          pixelSize + 0.1, // tiny overlap avoids subpixel gaps
          pixelSize + 0.1,
        ),
        paint,
      );
    }

    void drawHLine(int x1, int x2, int y, Paint paint) {
      for (int x = x1; x <= x2; x++) {
        drawPixel(x, y, paint);
      }
    }

    // ── ROW 0: Top dome outline ───────────────────────────────
    drawHLine(8, 12, 0, pBlack);

    // ── ROW 1: Forehead curvature ────────────────────────────
    drawHLine(6, 7, 1, pBlack);
    drawHLine(8, 9, 1, pSuitRed);
    drawPixel(10, 1, pWebLine); // Center web spine
    drawHLine(11, 12, 1, pSuitRed);
    drawHLine(13, 14, 1, pBlack);

    // ── ROW 2: Upper forehead web arch ───────────────────────
    drawHLine(4, 5, 2, pBlack);
    drawHLine(6, 9, 2, pSuitRed);
    drawPixel(10, 2, pWebLine);
    drawHLine(11, 14, 2, pSuitRed);
    drawHLine(15, 16, 2, pBlack);

    // ── ROW 3: Forehead web arch ─────────────────────────────
    drawHLine(3, 3, 3, pBlack);
    drawHLine(4, 5, 3, pSuitRed);
    drawHLine(6, 8, 3, pWebLine); // Curved web arc
    drawPixel(9, 3, pSuitRed);
    drawPixel(10, 3, pWebLine);
    drawPixel(11, 3, pSuitRed);
    drawHLine(12, 14, 3, pWebLine); // Curved web arc
    drawHLine(15, 16, 3, pSuitRed);
    drawHLine(17, 17, 3, pBlack);

    // ── ROW 4: Eyebrow frame ──────────────────────────────────
    drawHLine(2, 2, 4, pBlack);
    drawHLine(3, 4, 4, pSuitRed);
    drawHLine(5, 7, 4, pBlack); // Left eye top black rim
    drawHLine(8, 9, 4, pSuitRed);
    drawPixel(10, 4, pWebLine);
    drawHLine(11, 12, 4, pSuitRed);
    drawHLine(13, 15, 4, pBlack); // Right eye top black rim
    drawHLine(16, 17, 4, pSuitRed);
    drawHLine(18, 18, 4, pBlack);

    // ── ROW 5: Eye top curve & catchlight ─────────────────────
    drawHLine(1, 1, 5, pBlack);
    drawHLine(2, 3, 5, pSuitRed);
    drawPixel(4, 5, pBlack);
    if (leftBlink) {
      drawHLine(5, 7, 5, pSuitRed);
    } else {
      drawPixel(5, 5, pEyeSparkle);
      drawHLine(6, 7, 5, pEyeWhite);
    }
    drawPixel(8, 5, pBlack);
    drawPixel(9, 5, pSuitRed);
    drawPixel(10, 5, pWebLine);
    drawPixel(11, 5, pSuitRed);
    drawPixel(12, 5, pBlack);
    if (rightBlink) {
      drawHLine(13, 15, 5, pSuitRed);
    } else {
      drawPixel(13, 5, pEyeSparkle);
      drawHLine(14, 15, 5, pEyeWhite);
    }
    drawPixel(16, 5, pBlack);
    drawHLine(17, 18, 5, pSuitRed);
    drawHLine(19, 19, 5, pBlack);

    // ── ROW 6: Big adorable eye center & reflections ──────────
    drawPixel(1, 6, pBlack);
    drawHLine(2, 2, 6, pSuitRed);
    drawPixel(3, 6, pBlack);
    if (leftBlink) {
      drawHLine(4, 7, 6, pSuitRed);
    } else {
      drawPixel(4, 6, pEyeSparkle);
      drawPixel(5, 6, pEyeWhite);
      drawPixel(6, 6, pEyeIceBlue);
      drawPixel(7, 6, pEyeWhite);
    }
    drawPixel(8, 6, pBlack);
    drawPixel(9, 6, pSuitRed);
    drawPixel(10, 6, pWebLine);
    drawPixel(11, 6, pSuitRed);
    drawPixel(12, 6, pBlack);
    if (rightBlink) {
      drawHLine(13, 16, 6, pSuitRed);
    } else {
      drawPixel(13, 6, pEyeSparkle);
      drawPixel(14, 6, pEyeWhite);
      drawPixel(15, 6, pEyeIceBlue);
      drawPixel(16, 6, pEyeWhite);
    }
    drawPixel(17, 6, pBlack);
    drawHLine(18, 18, 6, pSuitRed);
    drawPixel(19, 6, pBlack);

    // ── ROW 7: Big cute eye body (Or Happy Wink Arc!) ─────────
    drawPixel(0, 7, pBlack);
    drawHLine(1, 2, 7, pSuitRed);
    if (leftBlink) {
      drawPixel(3, 7, pBlack);
      drawHLine(4, 7, 7, pBlack); // Cute closed anime eye arc ^
      drawPixel(8, 7, pBlack);
    } else {
      drawPixel(3, 7, pBlack);
      drawHLine(4, 6, 7, pEyeWhite);
      drawPixel(7, 7, pEyeIceBlue);
      drawPixel(8, 7, pBlack);
    }
    drawPixel(9, 7, pSuitRed);
    drawPixel(10, 7, pWebLine);
    drawPixel(11, 7, pSuitRed);
    if (rightBlink) {
      drawPixel(12, 7, pBlack);
      drawHLine(13, 16, 7, pBlack); // Cute closed anime eye arc ^
      drawPixel(17, 7, pBlack);
    } else {
      drawPixel(12, 7, pBlack);
      drawHLine(13, 15, 7, pEyeWhite);
      drawPixel(16, 7, pEyeIceBlue);
      drawPixel(17, 7, pBlack);
    }
    drawHLine(18, 19, 7, pSuitRed);
    drawPixel(20, 7, pBlack);

    // ── ROW 8: Eye lower body ─────────────────────────────────
    drawPixel(0, 8, pBlack);
    drawHLine(1, 2, 8, pSuitRed);
    drawPixel(3, 8, pBlack);
    if (leftBlink) {
      drawHLine(4, 7, 8, pSuitRed);
    } else {
      drawHLine(4, 7, 8, pEyeWhite);
    }
    drawPixel(8, 8, pBlack);
    drawPixel(9, 8, pSuitRed);
    drawPixel(10, 8, pWebLine);
    drawPixel(11, 8, pSuitRed);
    drawPixel(12, 8, pBlack);
    if (rightBlink) {
      drawHLine(13, 16, 8, pSuitRed);
    } else {
      drawHLine(13, 16, 8, pEyeWhite);
    }
    drawPixel(17, 8, pBlack);
    drawHLine(18, 19, 8, pSuitRed);
    drawPixel(20, 8, pBlack);

    // ── ROW 9: Eye bottom tapering ───────────────────────────
    drawPixel(0, 9, pBlack);
    drawHLine(1, 3, 9, pSuitRed);
    drawPixel(4, 9, pBlack);
    if (leftBlink) {
      drawHLine(5, 7, 9, pSuitRed);
    } else {
      drawHLine(5, 7, 9, pEyeWhite);
    }
    drawPixel(8, 9, pBlack);
    drawPixel(9, 9, pSuitRed);
    drawPixel(10, 9, pWebLine);
    drawPixel(11, 9, pSuitRed);
    drawPixel(12, 9, pBlack);
    if (rightBlink) {
      drawHLine(13, 15, 9, pSuitRed);
    } else {
      drawHLine(13, 15, 9, pEyeWhite);
    }
    drawPixel(16, 9, pBlack);
    drawHLine(17, 19, 9, pSuitRed);
    drawPixel(20, 9, pBlack);

    // ── ROW 10: Eye bottom black rim ─────────────────────────
    drawPixel(0, 10, pBlack);
    drawHLine(1, 4, 10, pSuitRed);
    drawHLine(5, 7, 10, pBlack); // Bottom eye outline
    drawHLine(8, 9, 10, pSuitRed);
    drawPixel(10, 10, pWebLine);
    drawHLine(11, 12, 10, pSuitRed);
    drawHLine(13, 15, 10, pBlack); // Bottom eye outline
    drawHLine(16, 19, 10, pSuitRed);
    drawPixel(20, 10, pBlack);

    // ── ROW 11: Chubby cheeks & Kawaii Pink Blush ─────────────
    drawPixel(0, 11, pBlack);
    drawPixel(1, 11, pSuitRed);
    drawHLine(2, 4, 11, pBlushPink); // Cute cheek blush!
    drawHLine(5, 9, 11, pSuitRed);
    drawPixel(10, 11, pWebLine);
    drawHLine(11, 15, 11, pSuitRed);
    drawHLine(16, 18, 11, pBlushPink); // Cute cheek blush!
    drawPixel(19, 11, pSuitRed);
    drawPixel(20, 11, pBlack);

    // ── ROW 12: Chubby cheeks & Kawaii Pink Blush ─────────────
    drawPixel(1, 12, pBlack);
    drawHLine(2, 4, 12, pBlushPink);
    drawHLine(5, 7, 12, pSuitRed);
    drawHLine(8, 9, 12, pWebLine); // Lower web curve
    drawPixel(10, 12, pWebLine);
    drawHLine(11, 12, 12, pWebLine); // Lower web curve
    drawHLine(13, 15, 12, pSuitRed);
    drawHLine(16, 18, 12, pBlushPink);
    drawPixel(19, 12, pBlack);

    // ── ROW 13: Lower cheeks & jawline transition ────────────
    drawPixel(1, 13, pBlack);
    drawHLine(2, 9, 13, pSuitRed);
    drawPixel(10, 13, pWebLine);
    drawHLine(11, 18, 13, pSuitRed);
    drawPixel(19, 13, pBlack);

    // ── ROW 14: Soft rounded chin & 3D shadow ────────────────
    drawHLine(2, 2, 14, pBlack);
    drawHLine(3, 4, 14, pShadowRed);
    drawHLine(5, 9, 14, pSuitRed);
    drawPixel(10, 14, pWebLine);
    drawHLine(11, 15, 14, pSuitRed);
    drawHLine(16, 17, 14, pShadowRed);
    drawHLine(18, 18, 14, pBlack);

    // ── ROW 15: Chin tapering & 3D shadow ────────────────────
    drawHLine(3, 4, 15, pBlack);
    drawHLine(5, 9, 15, pShadowRed);
    drawPixel(10, 15, pWebLine);
    drawHLine(11, 15, 15, pShadowRed);
    drawHLine(16, 17, 15, pBlack);

    // ── ROW 16: Chin bottom rim ──────────────────────────────
    drawHLine(5, 6, 16, pBlack);
    drawHLine(7, 9, 16, pShadowRed);
    drawPixel(10, 16, pWebLine);
    drawHLine(11, 13, 16, pShadowRed);
    drawHLine(14, 15, 16, pBlack);

    // ── ROW 17: Bottom chin contour ──────────────────────────
    drawHLine(7, 13, 17, pBlack);
  }

  @override
  bool shouldRepaint(covariant _CuteChibiPixelSpideyPainter oldDelegate) =>
      oldDelegate.blinkValue != blinkValue ||
      oldDelegate.isWinking != isWinking ||
      oldDelegate.showGlow != showGlow;
}
