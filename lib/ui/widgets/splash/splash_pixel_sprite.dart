import 'package:flutter/material.dart';

/// Accurate 17x27 upside-down hanging Spider-Man pixel-art character
/// with smooth, expressive eye-blinking animation.
class SplashPixelSprite extends StatelessWidget {
  const SplashPixelSprite({
    super.key,
    required this.width,
    required this.height,
    required this.blinkProgress,
  });

  final double width;
  final double height;
  final double blinkProgress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PixelSpiderSpritePainter(blinkProgress: blinkProgress),
      ),
    );
  }
}

class _PixelSpiderSpritePainter extends CustomPainter {
  const _PixelSpiderSpritePainter({
    required this.blinkProgress,
  });

  final double blinkProgress;

  // Exact rect lists extracted 1:1 from the user's provided SVG paths
  static const List<Rect> _blackRects = [
    Rect.fromLTWH(7, 0, 1, 1), Rect.fromLTWH(9, 0, 1, 1), Rect.fromLTWH(6, 1, 1, 1), Rect.fromLTWH(10, 1, 1, 1), Rect.fromLTWH(4, 2, 3, 1), Rect.fromLTWH(10, 2, 3, 1), Rect.fromLTWH(3, 3, 1, 1), Rect.fromLTWH(13, 3, 1, 1), Rect.fromLTWH(2, 4, 1, 1), Rect.fromLTWH(14, 4, 1, 1), Rect.fromLTWH(1, 5, 1, 1), Rect.fromLTWH(6, 5, 2, 1), Rect.fromLTWH(9, 5, 2, 1), Rect.fromLTWH(15, 5, 1, 1), Rect.fromLTWH(0, 6, 1, 1), Rect.fromLTWH(5, 6, 1, 1), Rect.fromLTWH(8, 6, 1, 1), Rect.fromLTWH(11, 6, 1, 1), Rect.fromLTWH(16, 6, 1, 1), Rect.fromLTWH(0, 7, 1, 1), Rect.fromLTWH(4, 7, 1, 1), Rect.fromLTWH(8, 7, 1, 1), Rect.fromLTWH(12, 7, 1, 1), Rect.fromLTWH(16, 7, 1, 1), Rect.fromLTWH(1, 8, 1, 1), Rect.fromLTWH(3, 8, 1, 1), Rect.fromLTWH(7, 8, 1, 1), Rect.fromLTWH(9, 8, 1, 1), Rect.fromLTWH(13, 8, 1, 1), Rect.fromLTWH(15, 8, 1, 1), Rect.fromLTWH(2, 9, 1, 1), Rect.fromLTWH(6, 9, 1, 1), Rect.fromLTWH(10, 9, 1, 1), Rect.fromLTWH(14, 9, 1, 1), Rect.fromLTWH(1, 10, 1, 1), Rect.fromLTWH(5, 10, 1, 1), Rect.fromLTWH(11, 10, 1, 1), Rect.fromLTWH(15, 10, 1, 1), Rect.fromLTWH(1, 11, 1, 1), Rect.fromLTWH(6, 11, 5, 1), Rect.fromLTWH(15, 11, 1, 1), Rect.fromLTWH(2, 12, 1, 1), Rect.fromLTWH(4, 12, 2, 1), Rect.fromLTWH(11, 12, 2, 1), Rect.fromLTWH(14, 12, 1, 1), Rect.fromLTWH(3, 13, 1, 1), Rect.fromLTWH(13, 13, 1, 1), Rect.fromLTWH(2, 14, 1, 1), Rect.fromLTWH(14, 14, 1, 1), Rect.fromLTWH(1, 15, 1, 1), Rect.fromLTWH(3, 15, 4, 1), Rect.fromLTWH(10, 15, 4, 1), Rect.fromLTWH(15, 15, 1, 1), Rect.fromLTWH(1, 16, 2, 1), Rect.fromLTWH(7, 16, 1, 1), Rect.fromLTWH(9, 16, 1, 1), Rect.fromLTWH(14, 16, 2, 1), Rect.fromLTWH(1, 17, 1, 1), Rect.fromLTWH(8, 17, 1, 1), Rect.fromLTWH(15, 17, 1, 1), Rect.fromLTWH(1, 18, 1, 1), Rect.fromLTWH(8, 18, 1, 1), Rect.fromLTWH(15, 18, 1, 1), Rect.fromLTWH(1, 19, 1, 1), Rect.fromLTWH(8, 19, 1, 1), Rect.fromLTWH(15, 19, 1, 1), Rect.fromLTWH(1, 20, 1, 1), Rect.fromLTWH(7, 20, 1, 1), Rect.fromLTWH(9, 20, 1, 1), Rect.fromLTWH(15, 20, 1, 1), Rect.fromLTWH(1, 21, 2, 1), Rect.fromLTWH(6, 21, 1, 1), Rect.fromLTWH(10, 21, 1, 1), Rect.fromLTWH(14, 21, 2, 1), Rect.fromLTWH(1, 22, 1, 1), Rect.fromLTWH(3, 22, 3, 1), Rect.fromLTWH(11, 22, 3, 1), Rect.fromLTWH(15, 22, 1, 1), Rect.fromLTWH(2, 23, 1, 1), Rect.fromLTWH(14, 23, 1, 1), Rect.fromLTWH(3, 24, 1, 1), Rect.fromLTWH(13, 24, 1, 1), Rect.fromLTWH(4, 25, 2, 1), Rect.fromLTWH(11, 25, 2, 1), Rect.fromLTWH(6, 26, 5, 1),
  ];

  static const List<Rect> _redRects = [
    Rect.fromLTWH(7, 1, 1, 1), Rect.fromLTWH(9, 1, 1, 1), Rect.fromLTWH(7, 2, 1, 1), Rect.fromLTWH(9, 2, 1, 1), Rect.fromLTWH(4, 3, 3, 1), Rect.fromLTWH(10, 3, 3, 1), Rect.fromLTWH(3, 4, 4, 1), Rect.fromLTWH(10, 4, 4, 1), Rect.fromLTWH(5, 5, 1, 1), Rect.fromLTWH(11, 5, 1, 1), Rect.fromLTWH(6, 6, 2, 1), Rect.fromLTWH(9, 6, 2, 1), Rect.fromLTWH(5, 7, 3, 1), Rect.fromLTWH(9, 7, 3, 1), Rect.fromLTWH(4, 8, 2, 1), Rect.fromLTWH(8, 8, 1, 1), Rect.fromLTWH(11, 8, 2, 1), Rect.fromLTWH(3, 9, 2, 1), Rect.fromLTWH(8, 9, 1, 1), Rect.fromLTWH(12, 9, 2, 1), Rect.fromLTWH(2, 10, 3, 1), Rect.fromLTWH(7, 10, 3, 1), Rect.fromLTWH(12, 10, 3, 1), Rect.fromLTWH(2, 11, 4, 1), Rect.fromLTWH(11, 11, 4, 1), Rect.fromLTWH(3, 12, 1, 1), Rect.fromLTWH(6, 12, 5, 1), Rect.fromLTWH(13, 12, 1, 1), Rect.fromLTWH(4, 13, 9, 1), Rect.fromLTWH(3, 14, 11, 1), Rect.fromLTWH(2, 15, 1, 1), Rect.fromLTWH(7, 15, 3, 1), Rect.fromLTWH(14, 15, 1, 1), Rect.fromLTWH(8, 16, 1, 1), Rect.fromLTWH(8, 20, 1, 1), Rect.fromLTWH(7, 21, 3, 1), Rect.fromLTWH(2, 22, 1, 1), Rect.fromLTWH(6, 22, 5, 1), Rect.fromLTWH(14, 22, 1, 1), Rect.fromLTWH(3, 23, 11, 1), Rect.fromLTWH(4, 24, 9, 1), Rect.fromLTWH(6, 25, 5, 1),
  ];

  static const List<Rect> _topWebRects = [
    Rect.fromLTWH(8, 0, 1, 1), Rect.fromLTWH(8, 1, 1, 1), Rect.fromLTWH(8, 2, 1, 1),
    Rect.fromLTWH(7, 3, 3, 1), Rect.fromLTWH(7, 4, 3, 1), Rect.fromLTWH(8, 5, 1, 1),
  ];

  static const List<Rect> _eyeRects = [
    Rect.fromLTWH(3, 16, 4, 1), Rect.fromLTWH(10, 16, 4, 1),
    Rect.fromLTWH(2, 17, 6, 1), Rect.fromLTWH(9, 17, 6, 1),
    Rect.fromLTWH(2, 18, 6, 1), Rect.fromLTWH(9, 18, 6, 1),
    Rect.fromLTWH(2, 19, 6, 1), Rect.fromLTWH(9, 19, 6, 1),
    Rect.fromLTWH(2, 20, 5, 1), Rect.fromLTWH(10, 20, 5, 1),
    Rect.fromLTWH(3, 21, 3, 1), Rect.fromLTWH(11, 21, 3, 1),
  ];

  static const List<Rect> _blueRects = [
    Rect.fromLTWH(2, 5, 3, 1), Rect.fromLTWH(12, 5, 3, 1), Rect.fromLTWH(1, 6, 4, 1), Rect.fromLTWH(12, 6, 4, 1), Rect.fromLTWH(1, 7, 3, 1), Rect.fromLTWH(13, 7, 3, 1), Rect.fromLTWH(2, 8, 1, 1), Rect.fromLTWH(6, 8, 1, 1), Rect.fromLTWH(10, 8, 1, 1), Rect.fromLTWH(14, 8, 1, 1), Rect.fromLTWH(5, 9, 1, 1), Rect.fromLTWH(7, 9, 1, 1), Rect.fromLTWH(9, 9, 1, 1), Rect.fromLTWH(11, 9, 1, 1), Rect.fromLTWH(6, 10, 1, 1), Rect.fromLTWH(10, 10, 1, 1),
  ];

  static final Paint _pBlack = Paint()
    ..color = const Color(0xFF000000)
    ..isAntiAlias = false;
  static final Paint _pRed = Paint()
    ..color = const Color(0xFFEB0000)
    ..isAntiAlias = false;
  static final Paint _pWhite = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..isAntiAlias = false;
  static final Paint _pBlue = Paint()
    ..color = const Color(0xFF0069CD)
    ..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final double pw = size.width / 17.0;
    final double ph = size.height / 27.0;

    void drawList(List<Rect> list, Paint paint) {
      for (final r in list) {
        canvas.drawRect(
          Rect.fromLTWH(
            r.left * pw,
            r.top * ph,
            r.width * pw + 0.08,
            r.height * ph + 0.08,
          ),
          paint,
        );
      }
    }

    drawList(_blueRects, _pBlue);
    drawList(_redRects, _pRed);
    // Solid red mask background underneath eye sockets so blinking never exposes
    // a transparent hole showing the splash background through Spider-Man's head!
    drawList(_eyeRects, _pRed);
    drawList(_blackRects, _pBlack);
    drawList(_topWebRects, _pWhite);

    // ── Animated Eyes with Blink Compression ──────────────────────────
    final b = blinkProgress.clamp(0.0, 1.0);
    const eyeCenterY = 18.5;
    final scaleY = (1.0 - b * 0.92).clamp(0.08, 1.0);

    for (final r in _eyeRects) {
      final scaledTop = eyeCenterY + (r.top - eyeCenterY) * scaleY;
      final scaledH = r.height * scaleY;
      canvas.drawRect(
        Rect.fromLTWH(
          r.left * pw,
          scaledTop * ph,
          r.width * pw + 0.08,
          scaledH * ph + 0.08,
        ),
        _pWhite,
      );
    }

    // Eyelid crease when squinting / blinking
    if (b > 0.65) {
      final creaseH = 1.0 * ph;
      final creaseY = eyeCenterY * ph - creaseH / 2.0;
      canvas.drawRect(
        Rect.fromLTWH(2.5 * pw, creaseY, 5.0 * pw, creaseH),
        _pBlack,
      );
      canvas.drawRect(
        Rect.fromLTWH(9.5 * pw, creaseY, 5.0 * pw, creaseH),
        _pBlack,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PixelSpiderSpritePainter oldDelegate) =>
      oldDelegate.blinkProgress != blinkProgress;
}
