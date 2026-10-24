import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Replicates the neon-blue pixel-art border frame from the reference image.
/// Uses a 9-slice style with orange pixel corners and blue sides.
class PixelBorderFrame extends StatelessWidget {
  const PixelBorderFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pixelBorderBg,
        border: Border.all(color: AppColors.neonBlue, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withValues(alpha: 0.6),
            blurRadius: 14,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          child,
          // ── Neon inner line ───────────────────────────────
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.borderBlue.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          // ── Orange pixel corners ───────────────────────────
          ..._corners(),
        ],
      ),
    );
  }

  List<Widget> _corners() {
    const size = 18.0;
    const color = AppColors.orangeCorner;
    return [
      _corner(top: 0, left: 0, isTop: true, isLeft: true, color: color, size: size),
      _corner(top: 0, right: 0, isTop: true, isLeft: false, color: color, size: size),
      _corner(bottom: 0, left: 0, isTop: false, isLeft: true, color: color, size: size),
      _corner(bottom: 0, right: 0, isTop: false, isLeft: false, color: color, size: size),
    ];
  }

  Widget _corner({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
    required Color color,
    required double size,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CornerPainter(
            color: color,
            isTop: isTop,
            isLeft: isLeft,
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter({
    required this.color,
    required this.isTop,
    required this.isLeft,
  });

  final Color color;
  final bool isTop;
  final bool isLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const stroke = 4.0;

    // Horizontal arm of L-shape
    final y = isTop ? 0.0 : size.height - stroke;
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, stroke), paint);

    // Vertical arm of L-shape
    final x = isLeft ? 0.0 : size.width - stroke;
    canvas.drawRect(Rect.fromLTWH(x, 0, stroke, size.height), paint);

    // Pixel corner accent block
    final cornerX = isLeft ? 0.0 : size.width - 6.0;
    final cornerY = isTop ? 0.0 : size.height - 6.0;
    canvas.drawRect(Rect.fromLTWH(cornerX, cornerY, 6.0, 6.0), paint);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isTop != isTop ||
      oldDelegate.isLeft != isLeft;
}
