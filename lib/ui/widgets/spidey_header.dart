import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// The top header bar — "SPIDEY 🕷️ TRACKER" with pixel font + ruler ticks.
class SpideyHeader extends StatelessWidget {
  const SpideyHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.deepBlue,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title row ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              children: [
                // Left spider icon box
                _iconBox(
                  child: const Text('🕷️', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(width: 8),
                // Title
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4, horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.neonBlue, width: 2),
                      color: AppColors.darkNavy,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'SPIDEY ',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 11,
                            color: AppColors.textWhite,
                            letterSpacing: 1,
                          ),
                        ),
                        // Spider-Man eyes icon (two red dots)
                        _spiderEyes(),
                        Text(
                          ' TRACKER',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 11,
                            color: AppColors.textWhite,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Right spider icon box
                _iconBox(
                  child: const Text('🕸️', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
          // ── Ruler tick strip ──────────────────────────────
          _RulerStrip(),
        ],
      ),
    );
  }

  Widget _iconBox({required Widget child}) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        border: Border.all(color: AppColors.neonBlue, width: 2),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget _spiderEyes() {
    return Row(
      children: [
        _eye(),
        const SizedBox(width: 4),
        _eye(),
      ],
    );
  }

  Widget _eye() {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: AppColors.spiderRed,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.spiderRed.withOpacity(0.8),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}

class _RulerStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: CustomPaint(
        painter: _RulerPainter(),
        size: Size(MediaQuery.of(context).size.width, 14),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.neonBlue.withOpacity(0.7)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 8) {
      final isMajor = (x / 8).round() % 4 == 0;
      final tickH = isMajor ? 10.0 : 5.0;
      canvas.drawLine(
        Offset(x, size.height - tickH),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
