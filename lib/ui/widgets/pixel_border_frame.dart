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
            color: AppColors.neonBlue.withOpacity(0.6),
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
                    color: AppColors.borderBlue.withOpacity(0.4),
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
      _corner(top: 0, left: 0, color: color, size: size),
      _corner(top: 0, right: 0, color: color, size: size),
      _corner(bottom: 0, left: 0, color: color, size: size),
      _corner(bottom: 0, right: 0, color: color, size: size),
    ];
  }

  Widget _corner({
    double? top,
    double? bottom,
    double? left,
    double? right,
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
        child: CustomPaint(painter: _CornerPainter(color: color)),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Draw a pixel-art L-shape
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 4), paint);
    canvas.drawRect(Rect.fromLTWH(0, 0, 4, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
