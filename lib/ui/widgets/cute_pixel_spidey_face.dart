import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import 'spidey_image_data.dart';

/// Authentic Pixel-Art Spider-Man Face from `assets/images/image.png`
/// featuring an expressive, animated eye-blinking and playful winking effect.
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
  Timer? _blinkTimer;
  bool _isWinking = false;

  @override
  void initState() {
    super.initState();
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
    );

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    final nextDelay = 2200 + Random().nextInt(2800);
    _blinkTimer = Timer(Duration(milliseconds: nextDelay), () {
      if (!mounted) return;
      _triggerBlink();
    });
  }

  void _triggerBlink({bool isWink = false}) {
    if (!mounted || _blinkCtrl.isAnimating) return;
    _isWinking = isWink;
    _blinkCtrl.forward().then((_) {
      if (!mounted) return;
      Future.delayed(const Duration(milliseconds: 60), () {
        if (!mounted) return;
        _blinkCtrl.reverse().then((_) {
          if (!mounted) return;
          _isWinking = false;
          _scheduleNextBlink();
        });
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.selectionClick();
    widget.onTap?.call();
    _triggerBlink(isWink: Random().nextBool());
  }

  @override
  Widget build(BuildContext context) {
    Widget face = SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Base image from assets/images/image.png with in-memory fallback
          Image.asset(
            'assets/images/image.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => Image.memory(
              kSpideyImageBytes,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
            ),
          ),

          // 2. Animated Eye-Blinking Overlay
          AnimatedBuilder(
            animation: _blinkCtrl,
            builder: (context, _) {
              if (_blinkCtrl.value <= 0.0) {
                return const SizedBox.shrink();
              }
              return CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _SpideyImageBlinkPainter(
                  blinkValue: _blinkCtrl.value,
                  isWinking: _isWinking,
                ),
              );
            },
          ),
        ],
      ),
    );

    if (widget.showGlow) {
      face = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.spiderRed.withValues(alpha: 0.35),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: face,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: face,
    );
  }
}

class _SpideyImageBlinkPainter extends CustomPainter {
  const _SpideyImageBlinkPainter({
    required this.blinkValue,
    required this.isWinking,
  });

  final double blinkValue;
  final bool isWinking;

  // Native dimensions of image.png: 206 x 216
  static const double _imgWidth = 206.0;
  static const double _imgHeight = 216.0;

  // Exact 5 bounding rectangles for left eye & right eye in image.png
  static const List<Rect> _leftEyeRects = [
    Rect.fromLTWH(26, 72, 42, 8),
    Rect.fromLTWH(26, 80, 56, 2),
    Rect.fromLTWH(14, 82, 68, 12),
    Rect.fromLTWH(14, 94, 80, 42),
    Rect.fromLTWH(26, 136, 56, 14),
  ];

  static const List<Rect> _rightEyeRects = [
    Rect.fromLTWH(136, 70, 42, 10),
    Rect.fromLTWH(122, 80, 56, 2),
    Rect.fromLTWH(122, 82, 68, 12),
    Rect.fromLTWH(108, 94, 82, 42),
    Rect.fromLTWH(122, 136, 56, 14),
  ];

  // Exact mask colors matching image.png
  static const Color _cMaskRed = Color(0xFFEB5247);
  static const Color _cDarkSeam = Color(0xFF1E1E14);

  @override
  void paint(Canvas canvas, Size size) {
    final b = blinkValue.clamp(0.0, 1.0);
    if (b <= 0.0) return;

    // Scale from image.png (206x216) to actual widget size
    final scaleX = size.width / _imgWidth;
    final scaleY = size.height / _imgHeight;

    canvas.save();
    canvas.scale(scaleX, scaleY);

    final paintRed = Paint()
      ..color = _cMaskRed
      ..isAntiAlias = false
      ..style = PaintingStyle.fill;

    final paintSeam = Paint()
      ..color = _cDarkSeam
      ..isAntiAlias = false
      ..style = PaintingStyle.fill;

    void drawEyeBlink({
      required List<Rect> eyeRects,
      required double topY,
      required double bottomY,
      required double centerY,
      required double seamX,
      required double seamW,
    }) {
      canvas.save();

      // Clip strictly within the pixel boundary of this eye
      final eyePath = Path();
      for (final r in eyeRects) {
        eyePath.addRect(r);
      }
      canvas.clipPath(eyePath);

      // Eyelid closes smoothly from top & bottom towards centerY
      final currentTopEyelidBottom = topY + (centerY - topY) * b;
      final currentBottomEyelidTop = bottomY - (bottomY - centerY) * b;

      // Draw upper eyelid (Red mask)
      canvas.drawRect(
        Rect.fromLTRB(seamX - 5, topY - 2, seamX + seamW + 5, currentTopEyelidBottom),
        paintRed,
      );

      // Draw lower eyelid (Red mask)
      canvas.drawRect(
        Rect.fromLTRB(seamX - 5, currentBottomEyelidTop, seamX + seamW + 5, bottomY + 2),
        paintRed,
      );

      // Draw dark eyelid seam line at eyelid meeting point
      if (b >= 0.45) {
        final seamAlpha = ((b - 0.45) / 0.55).clamp(0.0, 1.0);
        paintSeam.color = _cDarkSeam.withValues(alpha: seamAlpha);
        const seamHeight = 5.0;
        canvas.drawRect(
          Rect.fromLTWH(seamX, centerY - (seamHeight / 2), seamW, seamHeight),
          paintSeam,
        );
      }

      canvas.restore();
    }

    // Left Eye: Y=72 to 150, CenterY=111, X=14 to 94 (Width=80)
    final leftBlink = !isWinking;
    if (leftBlink) {
      drawEyeBlink(
        eyeRects: _leftEyeRects,
        topY: 72.0,
        bottomY: 150.0,
        centerY: 111.0,
        seamX: 14.0,
        seamW: 80.0,
      );
    }

    // Right Eye: Y=70 to 150, CenterY=110, X=108 to 190 (Width=82)
    drawEyeBlink(
      eyeRects: _rightEyeRects,
      topY: 70.0,
      bottomY: 150.0,
      centerY: 110.0,
      seamX: 108.0,
      seamW: 82.0,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpideyImageBlinkPainter oldDelegate) =>
      oldDelegate.blinkValue != blinkValue || oldDelegate.isWinking != isWinking;
}
