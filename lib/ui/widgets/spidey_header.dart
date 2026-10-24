import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Top header bar — "SPIDEY TRACKER" with iconic angled Spider-Man eyes,
/// Multiverse branding, and interactive operative alias display.
class SpideyHeader extends StatelessWidget {
  const SpideyHeader({
    super.key,
    this.spideyName,
    this.onChangeIdentity,
    this.onToggleHangingSpidey,
    this.isSpideyHanging = false,
  });

  final String? spideyName;
  final VoidCallback? onChangeIdentity;
  final VoidCallback? onToggleHangingSpidey;
  final bool isSpideyHanging;

  @override
  Widget build(BuildContext context) {
    final activeName = spideyName?.trim().isNotEmpty == true
        ? spideyName!
        : 'SELECT SPIDEY ALIAS';

    return Container(
      color: AppColors.deepBlue,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Main title bar ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              children: [
                // Left badge box (Toggles hanging mini Spidey)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onToggleHangingSpidey?.call();
                  },
                  child: _iconBox(
                    isActive: isSpideyHanging,
                    child: const Text('🕷️', style: TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 8),

                // Center main title box with detailed Spidey eyes
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.neonBlue, width: 2),
                      color: AppColors.darkNavy,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonBlue.withValues(alpha: 0.25),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'SPIDEY ',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 10,
                                color: AppColors.textWhite,
                                letterSpacing: 1.2,
                              ),
                            ),
                            // Detailed iconic angular Spidey eye lenses
                            const DetailedSpideyEyes(width: 32, height: 16),
                            Text(
                              ' TRACKER',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 10,
                                color: AppColors.textWhite,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        // Multiverse Sub-banner
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.spiderRed,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'MULTIVERSE SPIDER-RADAR',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 5.5,
                                color: AppColors.neonBlue,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.spiderRed,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Right web box
                _iconBox(
                  child: const Text('🕸️', style: TextStyle(fontSize: 20)),
                ),
              ],
            ),
          ),

          // ── Operative alias strip ──────────────────────────
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChangeIdentity?.call();
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.deepBlue.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(
                  color: AppColors.spiderRed.withValues(alpha: 0.7),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('⚡', style: TextStyle(fontSize: 10)),
                  const SizedBox(width: 6),
                  Text(
                    'OPERATIVE: ',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 6,
                      color: AppColors.spiderRed,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      activeName,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 6.5,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.neonBlue.withValues(alpha: 0.9),
                    size: 13,
                  ),
                ],
              ),
            ),
          ),

          // ── Ruler tick strip ───────────────────────────────
          const SizedBox(height: 2),
          _RulerStrip(),
        ],
      ),
    );
  }

  Widget _iconBox({required Widget child, bool isActive = false}) {
    final borderColor = isActive ? AppColors.spiderRed : AppColors.neonBlue;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: isActive ? AppColors.spiderRed.withValues(alpha: 0.15) : AppColors.darkNavy,
        border: Border.all(color: borderColor, width: isActive ? 2.5 : 2),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: isActive ? 0.5 : 0.2),
            blurRadius: isActive ? 8 : 4,
            spreadRadius: isActive ? 1 : 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Detailed comic-book style angled Spider-Man eyes with black rim and white reflective lens
class DetailedSpideyEyes extends StatelessWidget {
  const DetailedSpideyEyes({super.key, this.width = 34, this.height = 18});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SpideyEyesPainter(),
      ),
    );
  }
}

class _SpideyEyesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final eyeW = w * 0.44;
    final gap = w * 0.12;

    // Paints
    final blackOutlinePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final redGlowPaint = Paint()
      ..color = AppColors.spiderRed
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final whiteLensPaint = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;

    final lensHighlightPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    // ── Left Eye (slanted up to the left) ────────────────────────
    const leftX = 0.0;
    final leftPath = Path()
      ..moveTo(leftX + eyeW * 0.95, h * 0.85) // bottom inner point
      ..quadraticBezierTo(
        leftX + eyeW * 0.4, h * 0.65,
        leftX + eyeW * 0.05, h * 0.1, // top outer sharp peak
      )
      ..quadraticBezierTo(
        leftX + eyeW * 0.0, h * 0.7,
        leftX + eyeW * 0.85, h * 0.95, // bottom outer curve
      )
      ..close();

    // Red glow outline
    canvas.drawPath(leftPath, redGlowPaint);
    // Black bold comic contour
    canvas.drawPath(leftPath, blackOutlinePaint);

    // Inner White Lens (slightly scaled down)
    final leftInnerPath = Path()
      ..moveTo(leftX + eyeW * 0.85, h * 0.80)
      ..quadraticBezierTo(
        leftX + eyeW * 0.42, h * 0.60,
        leftX + eyeW * 0.14, h * 0.22,
      )
      ..quadraticBezierTo(
        leftX + eyeW * 0.12, h * 0.68,
        leftX + eyeW * 0.78, h * 0.88,
      )
      ..close();
    canvas.drawPath(leftInnerPath, whiteLensPaint);
    canvas.drawPath(leftInnerPath, lensHighlightPaint);

    // ── Right Eye (Mirrored, slanted up to the right) ───────────
    final rightX = eyeW + gap;
    final rightPath = Path()
      ..moveTo(rightX + eyeW * 0.05, h * 0.85) // bottom inner point
      ..quadraticBezierTo(
        rightX + eyeW * 0.6, h * 0.65,
        rightX + eyeW * 0.95, h * 0.1, // top outer sharp peak
      )
      ..quadraticBezierTo(
        rightX + eyeW * 1.0, h * 0.7,
        rightX + eyeW * 0.15, h * 0.95, // bottom outer curve
      )
      ..close();

    // Red glow outline
    canvas.drawPath(rightPath, redGlowPaint);
    // Black bold comic contour
    canvas.drawPath(rightPath, blackOutlinePaint);

    // Inner White Lens
    final rightInnerPath = Path()
      ..moveTo(rightX + eyeW * 0.15, h * 0.80)
      ..quadraticBezierTo(
        rightX + eyeW * 0.58, h * 0.60,
        rightX + eyeW * 0.86, h * 0.22,
      )
      ..quadraticBezierTo(
        rightX + eyeW * 0.88, h * 0.68,
        rightX + eyeW * 0.22, h * 0.88,
      )
      ..close();
    canvas.drawPath(rightInnerPath, whiteLensPaint);
    canvas.drawPath(rightInnerPath, lensHighlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RulerStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: CustomPaint(
        painter: _RulerPainter(),
        size: Size(MediaQuery.of(context).size.width, 12),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 8) {
      final isMajor = (x / 8).round() % 4 == 0;
      final tickH = isMajor ? 9.0 : 4.5;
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
