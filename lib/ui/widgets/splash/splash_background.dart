import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'splash_watermark_data.dart';

/// Full-screen background for Spider-Man theme:
/// 1. 6-stop vertical linear gradient (#061D47 -> #1345A4)
/// 2. Large spider emblem watermark from user's SVG, decoded directly from memory
///    (kSpiderWatermarkBytes) for instant, reliable rendering on Hot Reload without
///    asset-bundling restart dependencies.
/// 3. Exact SVG Spider Web Mesh (692x889) with 12 radial rays and 48 polygon mesh rings.
/// 4. Subtle retro 1px horizontal scanlines.
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.scaffoldBackgroundDecoration,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Spider Emblem Watermark (Large on whole screen background) ─
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Opacity(
                  opacity: 0.20, // Clearly and boldly visible watermark
                  child: Transform.translate(
                    offset: const Offset(0, -15),
                    child: Transform.scale(
                      scale: 0.96,
                      child: Image.memory(
                        kSpiderWatermarkBytes,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── 2. Exact SVG Spider Web Mesh (692x889) + Retro Scanlines ─────
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SpiderWebMeshAndScanlinesPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebLine {
  final double x1, y1, x2, y2, strokeWidth;
  const _WebLine(this.x1, this.y1, this.x2, this.y2, this.strokeWidth);
}

class _SpiderWebMeshAndScanlinesPainter extends CustomPainter {
  const _SpiderWebMeshAndScanlinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── 1. Retro Horizontal Scanlines ─────────────────────────────────
    final scanlinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double step = 4.0;
    for (double y = 0; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), scanlinePaint);
    }

    // ── 2. Natural Environmental Spider Web Meshes ───────────────────
    void drawWebMesh({
      required double anchorX,
      required double anchorY,
      required double scale,
      required double rayAlpha,
      required double ringAlpha,
    }) {
      canvas.save();
      canvas.translate(anchorX, anchorY);
      canvas.scale(scale);
      canvas.translate(-574.0, -314.5);

      final rayPaint = Paint()
        ..color = Colors.white.withValues(alpha: rayAlpha)
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final rayGlow = Paint()
        ..color = AppTheme.accentBlue.withValues(alpha: rayAlpha * 0.7)
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final ringPaint = Paint()
        ..color = Colors.white.withValues(alpha: ringAlpha)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final ringGlow = Paint()
        ..color = AppTheme.accentBlue.withValues(alpha: ringAlpha * 0.6)
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (final seg in _kWebMeshSegments) {
        final p1 = Offset(seg.x1, seg.y1);
        final p2 = Offset(seg.x2, seg.y2);
        final isRay = seg.strokeWidth > 3.0;

        if (isRay) {
          canvas.drawLine(p1, p2, rayGlow);
          canvas.drawLine(p1, p2, rayPaint);
        } else {
          canvas.drawLine(p1, p2, ringGlow);
          canvas.drawLine(p1, p2, ringPaint);
        }
      }

      canvas.restore();
    }

    // Top-right corner web (reduced size for a subtle, elegant look)
    final trScale = (w * 0.30 / 520.0).clamp(0.18, 0.26);
    drawWebMesh(
      anchorX: w + 8.0,
      anchorY: -8.0,
      scale: trScale,
      rayAlpha: 0.36,
      ringAlpha: 0.28,
    );

    // Bottom-left edge-corner web (organic environmental spiderweb accent)
    final blScale = (w * 0.26 / 520.0).clamp(0.15, 0.22);
    drawWebMesh(
      anchorX: -8.0,
      anchorY: h + 8.0,
      scale: blScale,
      rayAlpha: 0.26,
      ringAlpha: 0.20,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Exact 60 path segments extracted 1:1 from the user's provided spider web mesh SVG
const List<_WebLine> _kWebMeshSegments = [
  // 12 Radial Rays (stroke-width: 3.80667)
  _WebLine(573.758, 313.097, 1144.76, 313.097, 3.80667),
  _WebLine(574.709, 313.352, 1069.21, 598.852, 3.80667),
  _WebLine(575.406, 314.048, 860.906, 808.549, 3.80667),
  _WebLine(575.661, 315.0, 575.661, 886.0, 3.80667),
  _WebLine(575.406, 315.952, 289.906, 810.452, 3.80667),
  _WebLine(574.709, 316.648, 80.209, 602.148, 3.80667),
  _WebLine(573.758, 316.903, 2.75781, 316.903, 3.80667),
  _WebLine(572.806, 316.648, 78.3056, 31.1483, 3.80667),
  _WebLine(572.109, 315.952, 286.609, -178.549, 3.80667),
  _WebLine(571.854, 315.0, 571.854, -256.0, 3.80667),
  _WebLine(572.109, 314.048, 857.609, -180.452, 3.80667),
  _WebLine(572.806, 313.352, 1067.31, 27.8517, 3.80667),

  // Tier 1 Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(670.303, 315.369, 657.553, 362.953, 2.855),
  _WebLine(657.184, 363.593, 622.351, 398.426, 2.855),
  _WebLine(621.711, 398.796, 574.127, 411.546, 2.855),
  _WebLine(573.388, 411.546, 525.805, 398.796, 2.855),
  _WebLine(525.165, 398.426, 490.332, 363.593, 2.855),
  _WebLine(489.962, 362.953, 477.212, 315.369, 2.855),
  _WebLine(477.212, 314.631, 489.962, 267.047, 2.855),
  _WebLine(490.331, 266.407, 525.165, 231.574, 2.855),
  _WebLine(525.805, 231.204, 573.388, 218.454, 2.855),
  _WebLine(574.127, 218.455, 621.711, 231.204, 2.855),
  _WebLine(622.351, 231.574, 657.184, 266.407, 2.855),
  _WebLine(657.554, 267.047, 670.304, 314.631, 2.855),

  // Tier 2 Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(739.601, 411.176, 669.934, 480.843, 2.855),
  _WebLine(669.294, 481.212, 574.127, 506.712, 2.855),
  _WebLine(573.388, 506.712, 478.222, 481.212, 2.855),
  _WebLine(477.582, 480.843, 407.915, 411.176, 2.855),
  _WebLine(407.545, 410.536, 382.046, 315.37, 2.855),
  _WebLine(382.045, 314.631, 407.545, 219.464, 2.855),
  _WebLine(407.915, 218.824, 477.582, 149.157, 2.855),
  _WebLine(478.222, 148.788, 573.389, 123.288, 2.855),
  _WebLine(574.127, 123.288, 669.294, 148.788, 2.855),
  _WebLine(669.934, 149.157, 739.601, 218.824, 2.855),

  // Tier 3 Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(716.877, 563.629, 574.127, 601.879, 2.855),
  _WebLine(573.388, 601.879, 430.638, 563.629, 2.855),
  _WebLine(429.998, 563.26, 325.498, 458.759, 2.855),
  _WebLine(325.129, 458.119, 286.879, 315.369, 2.855),
  _WebLine(286.879, 314.631, 325.129, 171.881, 2.855),
  _WebLine(325.498, 171.241, 429.999, 66.7403, 2.855),
  _WebLine(430.638, 66.3709, 573.388, 28.1211, 2.855),
  _WebLine(574.127, 28.1211, 716.877, 66.3709, 2.855),

  // Tier 4 Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(764.461, 646.046, 574.127, 697.046, 2.855),
  _WebLine(573.388, 697.046, 383.055, 646.046, 2.855),
  _WebLine(382.415, 645.676, 243.081, 506.343, 2.855),
  _WebLine(242.712, 505.703, 191.712, 315.369, 2.855),
  _WebLine(191.712, 314.631, 242.712, 124.297, 2.855),
  _WebLine(243.081, 123.657, 382.415, -15.6764, 2.855),

  // Tier 5 Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(812.044, 728.463, 574.127, 792.212, 2.855),
  _WebLine(573.388, 792.212, 335.472, 728.463, 2.855),
  _WebLine(334.832, 728.093, 160.665, 553.926, 2.855),
  _WebLine(160.295, 553.286, 96.5454, 315.37, 2.855),
  _WebLine(96.5455, 314.631, 160.295, 76.7139, 2.855),
  _WebLine(160.664, 76.074, 334.832, -98.0931, 2.855),

  // Tier 6 Outer Concentric Polygon Mesh Rings (stroke-width: 2.855)
  _WebLine(859.627, 810.879, 574.127, 887.379, 2.855),
  _WebLine(573.388, 887.379, 287.888, 810.879, 2.855),
  _WebLine(287.248, 810.51, 78.2479, 601.509, 2.855),
  _WebLine(77.8785, 600.869, 1.37896, 315.369, 2.855),
  _WebLine(1.37895, 314.631, 77.8785, 29.1305, 2.855),
  _WebLine(78.2479, 28.4906, 287.248, -180.51, 2.855),
];
