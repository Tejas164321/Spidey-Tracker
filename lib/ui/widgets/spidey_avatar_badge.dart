import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// 9 distinct 2D comic / pixelated Spider-Man multiverse variants & expressions:
/// 1. Classic (Standard sleek Marvel comic angular eyes)
/// 2. Angry (Fierce battle-mode furrowed brow & sharp narrow fanged slits)
/// 3. BabyCute (Chibi / Baby Spidey with huge round puppy eyes & rosy blush)
/// 4. Miles (Miles Morales matte black mask with electric red webbing)
/// 5. Symbiote (Alien black suit with giant organic white eyes & spider crest)
/// 6. Gwen (Ghost-Spider white hood/mask, cyan web lines & magenta shadows)
/// 7. Spider2099 (Miguel O'Hara cyber-navy mask with blood-red skull fangs)
/// 8. Wink (Playful Peter Parker winking with one open eye and one closed wink)
/// 9. Scarlet (Ben Reilly Scarlet Spider with vintage 90s curved comic lenses)
enum SpideyAvatarStyle {
  classic,
  angry,
  babyCute,
  miles,
  symbiote,
  gwen,
  spider2099,
  wink,
  scarlet,
}

extension SpideyAvatarStyleExtension on SpideyAvatarStyle {
  String get displayName {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return 'CLASSIC SPIDEY';
      case SpideyAvatarStyle.angry:
        return 'ANGRY SPIDEY';
      case SpideyAvatarStyle.babyCute:
        return 'BABY CHIBI SPIDEY';
      case SpideyAvatarStyle.miles:
        return 'MILES MORALES';
      case SpideyAvatarStyle.symbiote:
        return 'SYMBIOTE SUIT';
      case SpideyAvatarStyle.gwen:
        return 'GHOST-SPIDER';
      case SpideyAvatarStyle.spider2099:
        return 'SPIDER-MAN 2099';
      case SpideyAvatarStyle.wink:
        return 'CHEEKY WINK SPIDEY';
      case SpideyAvatarStyle.scarlet:
        return 'SCARLET SPIDER';
    }
  }

  String get tagLine {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return 'Earth-616 Friendly Neighborhood Hero';
      case SpideyAvatarStyle.angry:
        return 'Battle-Damaged Sector Defender';
      case SpideyAvatarStyle.babyCute:
        return 'Chibi Multiverse Apprentice';
      case SpideyAvatarStyle.miles:
        return 'Earth-1610 Brooklyn Web-Warrior';
      case SpideyAvatarStyle.symbiote:
        return 'Klyntar Bonded Shadow Spidey';
      case SpideyAvatarStyle.gwen:
        return 'Earth-65 Dimension Rocker';
      case SpideyAvatarStyle.spider2099:
        return 'Earth-928 Nueva York Time-Gladiator';
      case SpideyAvatarStyle.wink:
        return 'Mid-Swing Wit & Web Slinger';
      case SpideyAvatarStyle.scarlet:
        return 'Clone Saga Rebel Slinger';
    }
  }

  /// Deterministically assigns a unique Spidey style from any seed (nickname, id, or uid)
  static SpideyAvatarStyle fromSeed(String seed) {
    if (seed.isEmpty) return SpideyAvatarStyle.classic;
    int hash = 5381;
    for (final code in seed.codeUnits) {
      hash = ((hash << 5) + hash) + code;
    }
    final index = hash.abs() % SpideyAvatarStyle.values.length;
    return SpideyAvatarStyle.values[index];
  }
}

/// A standalone 2D comic / pixelated Spider-Man face widget.
class SpideyAvatarBadge extends StatelessWidget {
  const SpideyAvatarBadge({
    super.key,
    required this.style,
    this.size = 46.0,
    this.showBorder = true,
    this.isOwn = false,
    this.onTap,
  });

  final SpideyAvatarStyle style;
  final double size;
  final bool showBorder;
  final bool isOwn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget avatar = CustomPaint(
      size: Size(size, size),
      painter: SpideyFacePainter(
        style: style,
        isOwn: isOwn,
        showBorder: showBorder,
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        child: avatar,
      );
    }

    return avatar;
  }
}

/// Paints the 100% 2D comic / pixelated Spider-Man face with mathematical accuracy.
/// Strictly NO gradients, NO blurry glow, NO white specular reflections.
class SpideyFacePainter extends CustomPainter {
  const SpideyFacePainter({
    required this.style,
    this.isOwn = false,
    this.showBorder = true,
    this.borderWidth = 2.4,
  });

  final SpideyAvatarStyle style;
  final bool isOwn;
  final bool showBorder;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // ── 1. Color Palette based on Spider-Man Variant ────────────────────
    Color maskColor;
    Color shadeColor;
    Color webColor;
    Color eyeRimColor = Colors.black;
    Color eyeFillColor = Colors.white;

    switch (style) {
      case SpideyAvatarStyle.classic:
      case SpideyAvatarStyle.wink:
        maskColor = AppColors.spiderRed; // #E23636
        shadeColor = const Color(0xFF991B1B);
        webColor = Colors.black;
        break;
      case SpideyAvatarStyle.angry:
        maskColor = const Color(0xFFC62828);
        shadeColor = const Color(0xFF7F0000);
        webColor = const Color(0xFF1A0000);
        break;
      case SpideyAvatarStyle.babyCute:
        maskColor = const Color(0xFFFF4757);
        shadeColor = const Color(0xFFD63031);
        webColor = const Color(0xFF2D3436);
        break;
      case SpideyAvatarStyle.miles:
        maskColor = const Color(0xFF1E1E24);
        shadeColor = const Color(0xFF111116);
        webColor = const Color(0xFFFF1744);
        eyeRimColor = const Color(0xFFFF1744);
        break;
      case SpideyAvatarStyle.symbiote:
        maskColor = const Color(0xFF0F0F14);
        shadeColor = const Color(0xFF050508);
        webColor = Colors.transparent;
        break;
      case SpideyAvatarStyle.gwen:
        maskColor = const Color(0xFFF8FAFC);
        shadeColor = const Color(0xFFCBD5E1);
        webColor = const Color(0xFF00E5FF);
        eyeRimColor = const Color(0xFFFF007F);
        break;
      case SpideyAvatarStyle.spider2099:
        maskColor = const Color(0xFF0F172A);
        shadeColor = const Color(0xFF050B14);
        webColor = const Color(0xFFFF1744);
        eyeRimColor = const Color(0xFFFF1744);
        eyeFillColor = const Color(0xFFFF1744);
        break;
      case SpideyAvatarStyle.scarlet:
        maskColor = const Color(0xFFD50000);
        shadeColor = const Color(0xFF8B0000);
        webColor = Colors.black;
        break;
    }

    // ── 2. Solid 2D Drop Shadow (No Blur) ──────────────────────────────
    final shadowPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    final shadowOffset = Offset(w * 0.04, h * 0.05);

    final maskPath = _createMaskPath(cx, cy, w, h);
    final shadowPath = maskPath.shift(shadowOffset);
    canvas.drawPath(shadowPath, shadowPaint);

    // ── 3. Base Mask Fill (Solid 2D Cell-Shaded) ────────────────────────
    final maskPaint = Paint()
      ..color = maskColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(maskPath, maskPaint);

    // Cell-shaded lower jaw & cheek plane
    final shadePath = Path()
      ..moveTo(cx - w * 0.38, cy + h * 0.12)
      ..quadraticBezierTo(cx, cy + h * 0.28, cx + w * 0.38, cy + h * 0.12)
      ..lineTo(cx + w * 0.32, cy + h * 0.34)
      ..quadraticBezierTo(cx, cy + h * 0.48, cx - w * 0.32, cy + h * 0.34)
      ..close();
    final shadePaint = Paint()
      ..color = shadeColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(shadePath, shadePaint);

    // ── 4. Web Lattice / Variant Decals ─────────────────────────────────
    if (webColor != Colors.transparent) {
      final webPaint = Paint()
        ..color = webColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.032)
        ..strokeCap = StrokeCap.round;

      if (style == SpideyAvatarStyle.spider2099) {
        // High-tech 2099 skull fangs and vertical spike crest
        _draw2099Fangs(canvas, cx, cy, w, h);
      } else if (style == SpideyAvatarStyle.gwen) {
        // Ghost spider cyan hood contour & web arcs
        _drawGwenHoodLines(canvas, cx, cy, w, h, webPaint);
      } else {
        // Classic / Miles / Angry / Baby / Wink / Scarlet Webbing
        _drawStandardWebbing(canvas, cx, cy, w, h, webPaint);
      }
    }

    if (style == SpideyAvatarStyle.symbiote) {
      // White spider alien crest on forehead
      _drawSymbioteForeheadCrest(canvas, cx, cy, w, h);
    }

    if (style == SpideyAvatarStyle.babyCute) {
      // Adorable blushed cheeks for baby Spidey
      final blushPaint = Paint()
        ..color = const Color(0xFFFF6B81)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx - w * 0.28, cy + h * 0.20), w * 0.09, blushPaint);
      canvas.drawCircle(Offset(cx + w * 0.28, cy + h * 0.20), w * 0.09, blushPaint);
    }

    // ── 5. Comic Ink Border around Mask Silhouette ──────────────────────
    if (showBorder) {
      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, borderWidth)
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(maskPath, borderPaint);
    }

    // ── 6. Characteristic Comic Eyes / Lenses ───────────────────────────
    _drawVariantEyes(canvas, cx, cy, w, h, eyeRimColor, eyeFillColor);
  }

  Path _createMaskPath(double cx, double cy, double w, double h) {
    if (style == SpideyAvatarStyle.babyCute) {
      // Slightly chubbier, rounder silhouette for baby Spidey
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: w * 0.88, height: h * 0.88),
            Radius.circular(w * 0.38),
          ),
        );
    }

    // Classic tapered comic mask silhouette
    final path = Path();
    path.moveTo(cx, cy - h * 0.44); // Top crest
    path.cubicTo(
      cx + w * 0.38, cy - h * 0.44, // Right upper curve
      cx + w * 0.46, cy + h * 0.02, // Right cheek
      cx + w * 0.30, cy + h * 0.36, // Right jaw
    );
    path.quadraticBezierTo(cx, cy + h * 0.46, cx - w * 0.30, cy + h * 0.36); // Chin
    path.cubicTo(
      cx - w * 0.46, cy + h * 0.02, // Left cheek
      cx - w * 0.38, cy - h * 0.44, // Left upper curve
      cx, cy - h * 0.44,            // Back to top
    );
    path.close();
    return path;
  }

  void _drawStandardWebbing(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    final hubY = cy - h * 0.02;

    // Radiating black ink web spokes
    canvas.drawLine(Offset(cx, hubY), Offset(cx, cy - h * 0.44), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx + w * 0.32, cy - h * 0.34), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx + w * 0.44, cy - h * 0.08), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx + w * 0.36, cy + h * 0.26), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx, cy + h * 0.44), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx - w * 0.36, cy + h * 0.26), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx - w * 0.44, cy - h * 0.08), paint);
    canvas.drawLine(Offset(cx, hubY), Offset(cx - w * 0.32, cy - h * 0.34), paint);

    // Transverse curved web loops
    final loop1 = Path()
      ..moveTo(cx - w * 0.16, cy - h * 0.18)
      ..quadraticBezierTo(cx, cy - h * 0.14, cx + w * 0.16, cy - h * 0.18);
    canvas.drawPath(loop1, paint);

    final loop2 = Path()
      ..moveTo(cx - w * 0.28, cy - h * 0.30)
      ..quadraticBezierTo(cx, cy - h * 0.24, cx + w * 0.28, cy - h * 0.30);
    canvas.drawPath(loop2, paint);
  }

  void _drawGwenHoodLines(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    // Elegant interior hood contours
    final hoodInner = Path()
      ..moveTo(cx - w * 0.36, cy + h * 0.32)
      ..quadraticBezierTo(cx - w * 0.40, cy - h * 0.30, cx, cy - h * 0.40)
      ..quadraticBezierTo(cx + w * 0.40, cy - h * 0.30, cx + w * 0.36, cy + h * 0.32);
    canvas.drawPath(hoodInner, paint);

    // Cyan web cross-threads on side hood panels
    canvas.drawLine(Offset(cx - w * 0.38, cy - h * 0.10), Offset(cx - w * 0.22, cy - h * 0.18), paint);
    canvas.drawLine(Offset(cx + w * 0.38, cy - h * 0.10), Offset(cx + w * 0.22, cy - h * 0.18), paint);
  }

  void _draw2099Fangs(Canvas canvas, double cx, double cy, double w, double h) {
    final fangPaint = Paint()
      ..color = const Color(0xFFFF1744)
      ..style = PaintingStyle.fill;
    final fangStroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.035);

    // Left downward red blade fang
    final leftFang = Path()
      ..moveTo(cx - w * 0.06, cy - h * 0.10)
      ..lineTo(cx - w * 0.36, cy - h * 0.16)
      ..lineTo(cx - w * 0.22, cy + h * 0.18)
      ..lineTo(cx - w * 0.12, cy + h * 0.34)
      ..lineTo(cx - w * 0.10, cy + h * 0.12)
      ..close();
    canvas.drawPath(leftFang, fangPaint);
    canvas.drawPath(leftFang, fangStroke);

    // Right downward red blade fang
    final rightFang = Path()
      ..moveTo(cx + w * 0.06, cy - h * 0.10)
      ..lineTo(cx + w * 0.36, cy - h * 0.16)
      ..lineTo(cx + w * 0.22, cy + h * 0.18)
      ..lineTo(cx + w * 0.12, cy + h * 0.34)
      ..lineTo(cx + w * 0.10, cy + h * 0.12)
      ..close();
    canvas.drawPath(rightFang, fangPaint);
    canvas.drawPath(rightFang, fangStroke);
  }

  void _drawSymbioteForeheadCrest(Canvas canvas, double cx, double cy, double w, double h) {
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final crest = Path()
      ..moveTo(cx, cy - h * 0.38)
      ..lineTo(cx + w * 0.08, cy - h * 0.28)
      ..lineTo(cx, cy - h * 0.22)
      ..lineTo(cx - w * 0.08, cy - h * 0.28)
      ..close();
    canvas.drawPath(crest, whitePaint);
  }

  void _drawVariantEyes(
    Canvas canvas,
    double cx,
    double cy,
    double w,
    double h,
    Color rimColor,
    Color lensColor,
  ) {
    if (style == SpideyAvatarStyle.spider2099) {
      // 2099 fangs already act as the eye motif
      return;
    }

    final eyeRimPaint = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, w * 0.065)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final lensPaint = Paint()
      ..color = lensColor
      ..style = PaintingStyle.fill;

    if (style == SpideyAvatarStyle.angry) {
      // ── Angry Spidey: Narrow, sharp, battle-slanted fanged eyes ───
      final leftEye = Path()
        ..moveTo(cx - w * 0.08, cy + h * 0.06) // Inner corner
        ..lineTo(cx - w * 0.38, cy - h * 0.16) // Outer sharp peak
        ..quadraticBezierTo(cx - w * 0.24, cy + h * 0.12, cx - w * 0.08, cy + h * 0.06)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      final rightEye = Path()
        ..moveTo(cx + w * 0.08, cy + h * 0.06)
        ..lineTo(cx + w * 0.38, cy - h * 0.16)
        ..quadraticBezierTo(cx + w * 0.24, cy + h * 0.12, cx + w * 0.08, cy + h * 0.06)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);

      // Furrowed brow line
      final browPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, w * 0.06);
      canvas.drawLine(Offset(cx - w * 0.40, cy - h * 0.20), Offset(cx - w * 0.06, cy + h * 0.02), browPaint);
      canvas.drawLine(Offset(cx + w * 0.40, cy - h * 0.20), Offset(cx + w * 0.06, cy + h * 0.02), browPaint);

    } else if (style == SpideyAvatarStyle.babyCute) {
      // ── Baby Cute Spidey: Huge round cartoon puppy-dog lenses ─────
      final leftRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - w * 0.20, cy), width: w * 0.28, height: h * 0.32),
        Radius.circular(w * 0.12),
      );
      canvas.drawRRect(leftRect, lensPaint);
      canvas.drawRRect(leftRect, eyeRimPaint);

      final rightRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + w * 0.20, cy), width: w * 0.28, height: h * 0.32),
        Radius.circular(w * 0.12),
      );
      canvas.drawRRect(rightRect, lensPaint);
      canvas.drawRRect(rightRect, eyeRimPaint);

    } else if (style == SpideyAvatarStyle.wink) {
      // ── Wink Spidey: Left eye wide open; right eye in playful wink ──
      // Left eye (Wide classic Marvel lens)
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.04)
        ..lineTo(cx - w * 0.36, cy - h * 0.14)
        ..quadraticBezierTo(cx - w * 0.22, cy + h * 0.18, cx - w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      // Right eye (Playful curved closed wink arc)
      final winkPath = Path()
        ..moveTo(cx + w * 0.08, cy + h * 0.02)
        ..quadraticBezierTo(cx + w * 0.22, cy - h * 0.10, cx + w * 0.36, cy + h * 0.02);
      final winkPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.4, w * 0.08)
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(winkPath, winkPaint);

      // Small comic wink accent marks
      final tickPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.04)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(cx + w * 0.38, cy - h * 0.04), Offset(cx + w * 0.44, cy - h * 0.08), tickPaint);
      canvas.drawLine(Offset(cx + w * 0.36, cy + h * 0.08), Offset(cx + w * 0.42, cy + h * 0.14), tickPaint);

    } else if (style == SpideyAvatarStyle.symbiote) {
      // ── Symbiote: Giant jagged organic alien white lenses ──────────
      final leftAlien = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.06)
        ..cubicTo(
          cx - w * 0.22, cy - h * 0.08,
          cx - w * 0.42, cy - h * 0.28,
          cx - w * 0.38, cy - h * 0.34,
        )
        ..cubicTo(
          cx - w * 0.46, cy + h * 0.04,
          cx - w * 0.30, cy + h * 0.26,
          cx - w * 0.06, cy + h * 0.06,
        )
        ..close();
      canvas.drawPath(leftAlien, lensPaint);
      canvas.drawPath(leftAlien, eyeRimPaint);

      final rightAlien = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.06)
        ..cubicTo(
          cx + w * 0.22, cy - h * 0.08,
          cx + w * 0.42, cy - h * 0.28,
          cx + w * 0.38, cy - h * 0.34,
        )
        ..cubicTo(
          cx + w * 0.46, cy + h * 0.04,
          cx + w * 0.30, cy + h * 0.26,
          cx + w * 0.06, cy + h * 0.06,
        )
        ..close();
      canvas.drawPath(rightAlien, lensPaint);
      canvas.drawPath(rightAlien, eyeRimPaint);

    } else if (style == SpideyAvatarStyle.miles) {
      // ── Miles Morales: Sharp comic eyes with vibrant red border ───
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.04)
        ..lineTo(cx - w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx - w * 0.22, cy + h * 0.18, cx - w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      final rightEye = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.04)
        ..lineTo(cx + w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx + w * 0.22, cy + h * 0.18, cx + w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);

    } else {
      // ── Classic / Scarlet / Gwen: Authentic Marvel Comic Lenses ────
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.04)
        ..lineTo(cx - w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx - w * 0.22, cy + h * 0.18, cx - w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      final rightEye = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.04)
        ..lineTo(cx + w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx + w * 0.22, cy + h * 0.18, cx + w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SpideyFacePainter oldDelegate) {
    return oldDelegate.style != style ||
        oldDelegate.isOwn != isOwn ||
        oldDelegate.showBorder != showBorder ||
        oldDelegate.borderWidth != borderWidth;
  }
}

/// Generates crisp, high-DPI 2D comic Spider-Man markers for Mapbox point annotations.
/// Bakes both the custom Spider-Man face and the comic nameplate into a single PNG byte buffer.
class SpideyMarkerGenerator {
  static final Map<String, Uint8List> _markerCache = {};

  static Future<Uint8List> generateMarkerBytes({
    required String nickname,
    required SpideyAvatarStyle style,
    required bool isOwn,
    double scale = 2.4,
  }) async {
    final cleanName = nickname.trim().isEmpty ? 'SPIDEY' : nickname.trim().toUpperCase();
    final cacheKey = '${cleanName}_${style.name}_$isOwn';
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    // Display string: truncated to 15 chars if too long
    String displayText = cleanName;
    if (displayText.length > 15) {
      displayText = '${displayText.substring(0, 13)}..';
    }
    if (isOwn) {
      displayText = '★ $displayText';
    }

    // Measure text size with 2D comic styling
    final textPainter = TextPainter(
      text: TextSpan(
        text: displayText,
        style: GoogleFonts.pressStart2p(
          fontSize: 7.0 * scale,
          color: Colors.white,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgePaddingH = 8.0 * scale;
    final badgePaddingV = 5.0 * scale;
    final badgeW = math.max(textPainter.width + badgePaddingH * 2, 60.0 * scale);
    final badgeH = textPainter.height + badgePaddingV * 2;

    final headSize = 44.0 * scale;
    final pointerH = 7.0 * scale;
    final speechTipH = 5.0 * scale;

    final totalW = math.max(badgeW + 12.0 * scale, headSize + 16.0 * scale);
    final totalH = badgeH + speechTipH + headSize + pointerH + 8.0 * scale;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, totalW, totalH));

    final cx = totalW / 2;

    // ── 1. Comic Nameplate Speech Banner ────────────────────────────────
    final badgeX = cx - badgeW / 2;
    final badgeY = 3.0 * scale;

    // Solid 2D black shadow (Offset 2.5, 3)
    final shadowRect = Rect.fromLTWH(
      badgeX + 2.5 * scale,
      badgeY + 3.0 * scale,
      badgeW,
      badgeH,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, Radius.circular(3.0 * scale)),
      Paint()..color = Colors.black,
    );

    // Banner fill
    final badgeFillColor = isOwn ? AppColors.spiderRed : const Color(0xFF131826);
    final badgeRect = Rect.fromLTWH(badgeX, badgeY, badgeW, badgeH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, Radius.circular(3.0 * scale)),
      Paint()..color = badgeFillColor,
    );

    // Accent line on top of banner
    final accentPaint = Paint()
      ..color = isOwn ? const Color(0xFFFF5252) : AppColors.spiderRed
      ..strokeWidth = 1.5 * scale;
    canvas.drawLine(
      Offset(badgeX + 3.0 * scale, badgeY + 1.5 * scale),
      Offset(badgeX + badgeW - 3.0 * scale, badgeY + 1.5 * scale),
      accentPaint,
    );

    // Comic black ink border
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, Radius.circular(3.0 * scale)),
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * scale,
    );

    // Speech bubble triangle pointing down to Spidey's head
    final speechTipPath = Path()
      ..moveTo(cx - 4.0 * scale, badgeY + badgeH)
      ..lineTo(cx, badgeY + badgeH + speechTipH)
      ..lineTo(cx + 4.0 * scale, badgeY + badgeH)
      ..close();
    canvas.drawPath(speechTipPath, Paint()..color = badgeFillColor);
    canvas.drawPath(
      speechTipPath,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * scale,
    );

    // Paint Text (with solid black stroke halo for comic legibility)
    final textOffset = Offset(
      cx - textPainter.width / 2,
      badgeY + (badgeH - textPainter.height) / 2,
    );

    // Black text shadow/stroke
    final strokePainter = TextPainter(
      text: TextSpan(
        text: displayText,
        style: GoogleFonts.pressStart2p(
          fontSize: 7.0 * scale,
          letterSpacing: 0.5,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 * scale
            ..color = Colors.black,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    strokePainter.paint(canvas, textOffset);
    textPainter.paint(canvas, textOffset);

    // ── 2. Spidey Head Avatar ──────────────────────────────────────────
    final headTop = badgeY + badgeH + speechTipH + 2.0 * scale;
    canvas.save();
    canvas.translate(cx - headSize / 2, headTop);

    final facePainter = SpideyFacePainter(
      style: style,
      isOwn: isOwn,
      showBorder: true,
      borderWidth: 2.2 * scale,
    );
    facePainter.paint(canvas, Size(headSize, headSize));
    canvas.restore();

    // ── 3. Downward Pin / Beacon Pointer Tip (At totalH) ────────────────
    final pointerTipY = totalH - 1.0 * scale;
    final pointerBaseY = headTop + headSize - 1.0 * scale;

    final pointerPath = Path()
      ..moveTo(cx - 4.5 * scale, pointerBaseY)
      ..lineTo(cx, pointerTipY)
      ..lineTo(cx + 4.5 * scale, pointerBaseY)
      ..close();

    // Pointer shadow
    canvas.drawPath(
      pointerPath.shift(Offset(1.5 * scale, 1.5 * scale)),
      Paint()..color = Colors.black,
    );

    // Pointer fill & ink border
    canvas.drawPath(
      pointerPath,
      Paint()..color = isOwn ? const Color(0xFFFFD54F) : AppColors.spiderRed,
    );
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 * scale,
    );

    // Complete recording and encode to PNG byte array
    final picture = recorder.endRecording();
    final image = await picture.toImage(totalW.toInt(), totalH.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    _markerCache[cacheKey] = bytes;
    return bytes;
  }
}
