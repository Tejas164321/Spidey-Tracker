import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// 8 distinct, highly detailed Spider-Man multiverse hero variants for map pins:
/// 1. Classic (Peter Parker Earth-616: Iconic red mask, black web grid, classic comic lenses)
/// 2. Miles (Miles Morales Earth-1610: Carbon black mask with electric crimson chevrons)
/// 3. Gwen (Ghost-Spider Earth-65: Sculpted white hood, cyan interior webbing, magenta cat-eyes)
/// 4. Spider2099 (Miguel O'Hara: Cyber-navy mask, blood-red skull fangs & techno visor)
/// 5. Symbiote (Alien Klyntar: Pure pitch black, alien spider crest & giant organic venom eyes)
/// 6. IronSpider (Stark Nanotech: Cherry crimson, gold nano-circuitry & golden cybernetic lenses)
/// 7. Scarlet (Ben Reilly: Scarlet red, seamless cowl, giant 90s Bagley comic lenses & hoodie collar)
/// 8. SpiderPunk (Hobie Brown: Rebel mask, anarchic web grid & 5 metallic chrome mohawk spikes)
enum SpideyAvatarStyle {
  classic,
  miles,
  gwen,
  spider2099,
  symbiote,
  ironSpider,
  scarlet,
  spiderPunk,
}

extension SpideyAvatarStyleExtension on SpideyAvatarStyle {
  String get displayName {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return 'PETER PARKER (616)';
      case SpideyAvatarStyle.miles:
        return 'MILES MORALES (1610)';
      case SpideyAvatarStyle.gwen:
        return 'GHOST-SPIDER (65)';
      case SpideyAvatarStyle.spider2099:
        return 'SPIDER-MAN 2099';
      case SpideyAvatarStyle.symbiote:
        return 'SYMBIOTE SUIT';
      case SpideyAvatarStyle.ironSpider:
        return 'IRON SPIDER (STARK)';
      case SpideyAvatarStyle.scarlet:
        return 'SCARLET SPIDER';
      case SpideyAvatarStyle.spiderPunk:
        return 'SPIDER-PUNK (HOBIE)';
    }
  }

  String get shortCode {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return 'PETER-616';
      case SpideyAvatarStyle.miles:
        return 'MILES-1610';
      case SpideyAvatarStyle.gwen:
        return 'GWEN-65';
      case SpideyAvatarStyle.spider2099:
        return '2099-NUEVA';
      case SpideyAvatarStyle.symbiote:
        return 'SYMBIOTE';
      case SpideyAvatarStyle.ironSpider:
        return 'IRON-STARK';
      case SpideyAvatarStyle.scarlet:
        return 'SCARLET';
      case SpideyAvatarStyle.spiderPunk:
        return 'PUNK-138';
    }
  }

  String get tagLine {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return 'Earth-616 Friendly Neighborhood Hero';
      case SpideyAvatarStyle.miles:
        return 'Earth-1610 Brooklyn Web-Warrior';
      case SpideyAvatarStyle.gwen:
        return 'Earth-65 Dimension Rocker & Drummer';
      case SpideyAvatarStyle.spider2099:
        return 'Earth-928 Nueva York Time-Gladiator';
      case SpideyAvatarStyle.symbiote:
        return 'Klyntar Bonded Shadow Spidey';
      case SpideyAvatarStyle.ironSpider:
        return 'Avengers Nanotech Powered Armor';
      case SpideyAvatarStyle.scarlet:
        return 'Clone Saga Rebel Slinger';
      case SpideyAvatarStyle.spiderPunk:
        return 'Earth-138 Anarchic Rock & Slinger';
    }
  }

  Color get themeColor {
    switch (this) {
      case SpideyAvatarStyle.classic:
        return AppColors.spiderRed;
      case SpideyAvatarStyle.miles:
        return const Color(0xFFFF1744);
      case SpideyAvatarStyle.gwen:
        return const Color(0xFFFF007F);
      case SpideyAvatarStyle.spider2099:
        return const Color(0xFF00E5FF);
      case SpideyAvatarStyle.symbiote:
        return const Color(0xFF9333EA);
      case SpideyAvatarStyle.ironSpider:
        return AppColors.goldenYellow;
      case SpideyAvatarStyle.scarlet:
        return const Color(0xFFFF5252);
      case SpideyAvatarStyle.spiderPunk:
        return const Color(0xFF00FFCC);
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

/// Paints the 100% 2D comic Spider-Man face with mathematical accuracy.
/// Strictly NO gradients, NO blurry glow, authentic Marvel comic ink styling.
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
        maskColor = AppColors.spiderRed;
        shadeColor = const Color(0xFF991B1B);
        webColor = Colors.black;
        break;
      case SpideyAvatarStyle.miles:
        maskColor = const Color(0xFF16161D);
        shadeColor = const Color(0xFF0A0A0E);
        webColor = const Color(0xFFFF1744);
        eyeRimColor = const Color(0xFFFF1744);
        break;
      case SpideyAvatarStyle.gwen:
        maskColor = const Color(0xFFF8FAFC);
        shadeColor = const Color(0xFFCBD5E1);
        webColor = const Color(0xFF00E5FF);
        eyeRimColor = const Color(0xFFFF007F);
        break;
      case SpideyAvatarStyle.spider2099:
        maskColor = const Color(0xFF0B132B);
        shadeColor = const Color(0xFF050914);
        webColor = const Color(0xFFFF1744);
        eyeRimColor = const Color(0xFFFF1744);
        eyeFillColor = const Color(0xFFFF1744);
        break;
      case SpideyAvatarStyle.symbiote:
        maskColor = const Color(0xFF09090D);
        shadeColor = const Color(0xFF040407);
        webColor = Colors.transparent;
        break;
      case SpideyAvatarStyle.ironSpider:
        maskColor = const Color(0xFFB71C1C);
        shadeColor = const Color(0xFF7F0000);
        webColor = const Color(0xFFFFD700);
        eyeRimColor = const Color(0xFFFFB300);
        eyeFillColor = const Color(0xFFFFF176);
        break;
      case SpideyAvatarStyle.scarlet:
        maskColor = const Color(0xFFD50000);
        shadeColor = const Color(0xFF8B0000);
        webColor = Colors.transparent; // Seamless classic 90s red cowl
        break;
      case SpideyAvatarStyle.spiderPunk:
        maskColor = const Color(0xFFDC2626);
        shadeColor = const Color(0xFF1E3A8A); // Denim-blue patch shade
        webColor = Colors.black;
        break;
    }

    // ── 2. Punk Spikes (Drawn behind the mask) ──────────────────────────
    if (style == SpideyAvatarStyle.spiderPunk) {
      _drawPunkMohawkSpikes(canvas, cx, cy, w, h);
    }

    // ── 3. Solid 2D Drop Shadow (No Blur) ──────────────────────────────
    final shadowPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    final shadowOffset = Offset(w * 0.04, h * 0.05);

    final maskPath = _createMaskPath(cx, cy, w, h);
    final shadowPath = maskPath.shift(shadowOffset);
    canvas.drawPath(shadowPath, shadowPaint);

    // ── 4. Base Mask Fill (Solid 2D Cell-Shaded) ────────────────────────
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

    // ── 5. Scarlet Spider Denim Hoodie Collar Peek ──────────────────────
    if (style == SpideyAvatarStyle.scarlet) {
      final denimPaint = Paint()
        ..color = const Color(0xFF1E40AF)
        ..style = PaintingStyle.fill;
      final collarPath = Path()
        ..moveTo(cx - w * 0.30, cy + h * 0.36)
        ..lineTo(cx - w * 0.18, cy + h * 0.46)
        ..lineTo(cx, cy + h * 0.38)
        ..lineTo(cx + w * 0.18, cy + h * 0.46)
        ..lineTo(cx + w * 0.30, cy + h * 0.36)
        ..quadraticBezierTo(cx, cy + h * 0.46, cx - w * 0.30, cy + h * 0.36)
        ..close();
      canvas.drawPath(collarPath, denimPaint);
      canvas.drawPath(
        collarPath,
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, w * 0.035),
      );
    }

    // ── 6. Iron Spider Gold Armor Bevels ────────────────────────────────
    if (style == SpideyAvatarStyle.ironSpider) {
      final goldPlatePaint = Paint()
        ..color = const Color(0xFFFFD700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.035);
      // Angular jaw brackets
      canvas.drawLine(
        Offset(cx - w * 0.24, cy + h * 0.24),
        Offset(cx - w * 0.12, cy + h * 0.38),
        goldPlatePaint,
      );
      canvas.drawLine(
        Offset(cx + w * 0.24, cy + h * 0.24),
        Offset(cx + w * 0.12, cy + h * 0.38),
        goldPlatePaint,
      );
    }

    // ── 7. Web Lattice / Hero Decals ────────────────────────────────────
    if (webColor != Colors.transparent) {
      final webPaint = Paint()
        ..color = webColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.032)
        ..strokeCap = StrokeCap.round;

      if (style == SpideyAvatarStyle.spider2099) {
        _draw2099Fangs(canvas, cx, cy, w, h);
      } else if (style == SpideyAvatarStyle.gwen) {
        _drawGwenHoodLines(canvas, cx, cy, w, h, webPaint);
      } else if (style == SpideyAvatarStyle.miles) {
        _drawMilesChevrons(canvas, cx, cy, w, h, webPaint);
      } else if (style == SpideyAvatarStyle.spiderPunk) {
        _drawPunkAnarchyWeb(canvas, cx, cy, w, h, webPaint);
      } else {
        _drawStandardWebbing(canvas, cx, cy, w, h, webPaint);
      }
    }

    if (style == SpideyAvatarStyle.symbiote) {
      _drawSymbioteForeheadCrest(canvas, cx, cy, w, h);
    }

    // ── 8. Comic Ink Border around Mask Silhouette ──────────────────────
    if (showBorder) {
      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, borderWidth)
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(maskPath, borderPaint);
    }

    // ── 9. Characteristic Comic Eyes / Lenses ───────────────────────────
    _drawVariantEyes(canvas, cx, cy, w, h, eyeRimColor, eyeFillColor);
  }

  Path _createMaskPath(double cx, double cy, double w, double h) {
    if (style == SpideyAvatarStyle.gwen) {
      // Signature Ghost-Spider sculpted white hood contour
      final path = Path();
      path.moveTo(cx, cy - h * 0.48); // Tall hood peak
      path.cubicTo(
        cx + w * 0.44, cy - h * 0.44,
        cx + w * 0.48, cy + h * 0.08,
        cx + w * 0.34, cy + h * 0.38,
      );
      path.quadraticBezierTo(cx, cy + h * 0.48, cx - w * 0.34, cy + h * 0.38);
      path.cubicTo(
        cx - w * 0.48, cy + h * 0.08,
        cx - w * 0.44, cy - h * 0.44,
        cx, cy - h * 0.48,
      );
      path.close();
      return path;
    }

    // Classic tapered comic mask silhouette
    final path = Path();
    path.moveTo(cx, cy - h * 0.44); // Top crest
    path.cubicTo(
      cx + w * 0.38, cy - h * 0.44,
      cx + w * 0.46, cy + h * 0.02,
      cx + w * 0.30, cy + h * 0.36,
    );
    path.quadraticBezierTo(cx, cy + h * 0.46, cx - w * 0.30, cy + h * 0.36);
    path.cubicTo(
      cx - w * 0.46, cy + h * 0.02,
      cx - w * 0.38, cy - h * 0.44,
      cx, cy - h * 0.44,
    );
    path.close();
    return path;
  }

  void _drawPunkMohawkSpikes(
      Canvas canvas, double cx, double cy, double w, double h) {
    final spikePaint = Paint()
      ..color = const Color(0xFFE2E8F0) // Chrome silver
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.035);

    // 5 prominent chrome spikes along the crown of the head
    final offsets = [-0.22, -0.11, 0.0, 0.11, 0.22];
    for (final xRatio in offsets) {
      final sx = cx + w * xRatio;
      final sy = cy - h * 0.42;
      final spikeHeight = h * (xRatio == 0.0 ? 0.20 : 0.16);

      final spike = Path()
        ..moveTo(sx - w * 0.04, sy)
        ..lineTo(sx, sy - spikeHeight)
        ..lineTo(sx + w * 0.04, sy)
        ..close();

      canvas.drawPath(spike, spikePaint);
      canvas.drawPath(spike, strokePaint);
    }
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

  void _drawMilesChevrons(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    // Miles Morales electric red chevron web pattern
    final chev1 = Path()
      ..moveTo(cx - w * 0.24, cy - h * 0.22)
      ..lineTo(cx, cy - h * 0.14)
      ..lineTo(cx + w * 0.24, cy - h * 0.22);
    canvas.drawPath(chev1, paint);

    final chev2 = Path()
      ..moveTo(cx - w * 0.32, cy - h * 0.32)
      ..lineTo(cx, cy - h * 0.24)
      ..lineTo(cx + w * 0.32, cy - h * 0.32);
    canvas.drawPath(chev2, paint);

    // Center vertical strike
    canvas.drawLine(Offset(cx, cy - h * 0.42), Offset(cx, cy + h * 0.36), paint);
  }

  void _drawPunkAnarchyWeb(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    // Criss-cross graffiti stitches
    canvas.drawLine(Offset(cx - w * 0.30, cy - h * 0.26), Offset(cx + w * 0.10, cy - h * 0.10), paint);
    canvas.drawLine(Offset(cx - w * 0.10, cy - h * 0.32), Offset(cx + w * 0.28, cy - h * 0.16), paint);
    canvas.drawLine(Offset(cx - w * 0.22, cy + h * 0.16), Offset(cx + w * 0.20, cy + h * 0.30), paint);
  }

  void _drawGwenHoodLines(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    // Interior hood contours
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

  void _drawSymbioteForeheadCrest(
      Canvas canvas, double cx, double cy, double w, double h) {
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

    if (style == SpideyAvatarStyle.symbiote) {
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

    } else if (style == SpideyAvatarStyle.scarlet) {
      // ── Scarlet Spider: Massive 90s Mark Bagley expressive curved comic eyes
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.12)
        ..cubicTo(
          cx - w * 0.26, cy - h * 0.10,
          cx - w * 0.44, cy - h * 0.26,
          cx - w * 0.42, cy - h * 0.30,
        )
        ..quadraticBezierTo(cx - w * 0.38, cy + h * 0.24, cx - w * 0.06, cy + h * 0.12)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      final rightEye = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.12)
        ..cubicTo(
          cx + w * 0.26, cy - h * 0.10,
          cx + w * 0.44, cy - h * 0.26,
          cx + w * 0.42, cy - h * 0.30,
        )
        ..quadraticBezierTo(cx + w * 0.38, cy + h * 0.24, cx + w * 0.06, cy + h * 0.12)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);

    } else if (style == SpideyAvatarStyle.gwen) {
      // ── Ghost-Spider: Sleek feline cat-eyes with hot magenta rims ──
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.04)
        ..lineTo(cx - w * 0.36, cy - h * 0.14)
        ..quadraticBezierTo(cx - w * 0.20, cy + h * 0.16, cx - w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);

      final rightEye = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.04)
        ..lineTo(cx + w * 0.36, cy - h * 0.14)
        ..quadraticBezierTo(cx + w * 0.20, cy + h * 0.16, cx + w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);

    } else if (style == SpideyAvatarStyle.ironSpider) {
      // ── Iron Spider: Cybernetic glowing gold lenses with reticle dot ─
      final leftEye = Path()
        ..moveTo(cx - w * 0.06, cy + h * 0.04)
        ..lineTo(cx - w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx - w * 0.22, cy + h * 0.18, cx - w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(leftEye, lensPaint);
      canvas.drawPath(leftEye, eyeRimPaint);
      canvas.drawCircle(Offset(cx - w * 0.18, cy + h * 0.03), 1.2, Paint()..color = const Color(0xFFD97706));

      final rightEye = Path()
        ..moveTo(cx + w * 0.06, cy + h * 0.04)
        ..lineTo(cx + w * 0.36, cy - h * 0.12)
        ..quadraticBezierTo(cx + w * 0.22, cy + h * 0.18, cx + w * 0.06, cy + h * 0.04)
        ..close();
      canvas.drawPath(rightEye, lensPaint);
      canvas.drawPath(rightEye, eyeRimPaint);
      canvas.drawCircle(Offset(cx + w * 0.18, cy + h * 0.03), 1.2, Paint()..color = const Color(0xFFD97706));

    } else {
      // ── Classic / Miles / Punk: Sharp Marvel Comic Lenses ──────────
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
  bool shouldRepaint(covariant SpideyFacePainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.isOwn != isOwn ||
      oldDelegate.showBorder != showBorder ||
      oldDelegate.borderWidth != borderWidth;
}

/// Offline in-memory raster cache for Mapbox marker byte arrays
final Map<String, Uint8List> _markerCache = {};

/// High-performance 2D comic Spider-Man map pin marker generator.
/// Paints 8 distinct multiverse hero faces, custom comic nameplates,
/// and spider-tracer anchor pointer needle.
class SpideyMarkerGenerator {
  static Future<Uint8List> generateMarkerBytes({
    required String nickname,
    required SpideyAvatarStyle style,
    required bool isOwn,
  }) async {
    final cacheKey = '${style.name}_${nickname}_${isOwn ? 1 : 0}';
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    const scale = 2.0;

    final trimmed = nickname.trim().toUpperCase();
    final cleanName = trimmed.length > 14 ? '${trimmed.substring(0, 12)}..' : trimmed;
    final heroTag = style.shortCode;
    final displayText = isOwn ? '$cleanName ★' : '$cleanName [$heroTag]';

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

    const badgePaddingH = 8.0 * scale;
    const badgePaddingV = 5.0 * scale;
    final badgeW = math.max(textPainter.width + badgePaddingH * 2, 60.0 * scale);
    final badgeH = textPainter.height + badgePaddingV * 2;

    const headSize = 44.0 * scale;
    const pointerH = 7.0 * scale;
    const speechTipH = 5.0 * scale;

    final totalW = math.max(badgeW + 12.0 * scale, headSize + 16.0 * scale);
    final totalH = badgeH + speechTipH + headSize + pointerH + 8.0 * scale;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, totalW, totalH));

    final cx = totalW / 2;

    // ── 1. Comic Nameplate Speech Banner ────────────────────────────────
    final badgeX = cx - badgeW / 2;
    const badgeY = 3.0 * scale;

    // Solid 2D black shadow (Offset 2.5, 3)
    final shadowRect = Rect.fromLTWH(
      badgeX + 2.5 * scale,
      badgeY + 3.0 * scale,
      badgeW,
      badgeH,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, const Radius.circular(3.0 * scale)),
      Paint()..color = Colors.black,
    );

    // Banner fill tailored to hero theme
    final badgeFillColor = isOwn ? AppColors.spiderRed : const Color(0xFF131826);
    final badgeRect = Rect.fromLTWH(badgeX, badgeY, badgeW, badgeH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, const Radius.circular(3.0 * scale)),
      Paint()..color = badgeFillColor,
    );

    // Accent line on top of banner (Hero specific theme color)
    final accentPaint = Paint()
      ..color = isOwn ? const Color(0xFFFF5252) : style.themeColor
      ..strokeWidth = 1.6 * scale;
    canvas.drawLine(
      Offset(badgeX + 3.0 * scale, badgeY + 1.5 * scale),
      Offset(badgeX + badgeW - 3.0 * scale, badgeY + 1.5 * scale),
      accentPaint,
    );

    // Comic black ink border
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, const Radius.circular(3.0 * scale)),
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

    // ── 2. Spidey Head Avatar (Detailed Multiverse Face) ────────────────
    final headTop = badgeY + badgeH + speechTipH + 2.0 * scale;
    canvas.save();
    canvas.translate(cx - headSize / 2, headTop);

    final facePainter = SpideyFacePainter(
      style: style,
      isOwn: isOwn,
      showBorder: true,
      borderWidth: 2.2 * scale,
    );
    facePainter.paint(canvas, const Size(headSize, headSize));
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
      pointerPath.shift(const Offset(1.5 * scale, 1.5 * scale)),
      Paint()..color = Colors.black,
    );

    // Pointer fill & ink border
    canvas.drawPath(
      pointerPath,
      Paint()..color = isOwn ? const Color(0xFFFFD54F) : style.themeColor,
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
