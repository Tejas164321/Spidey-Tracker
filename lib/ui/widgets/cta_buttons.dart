import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Gamified dual arcade action buttons — SPIDEY SENSE & DROP BEACON in authentic
/// retro comic pixel-art style with thick black ink borders and 3D arcade depth.
class CtaButtons extends StatelessWidget {
  const CtaButtons({
    super.key,
    required this.onPingRadar,
    required this.onDropBeacon,
  });

  final VoidCallback onPingRadar;
  final VoidCallback onDropBeacon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.deepBlue,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          // ── 1. Spider-Man Red Comic Action Button: SPIDEY SENSE ────
          Expanded(
            child: _ComicPixelButton(
              title: 'SPIDEY SENSE',
              subtitle: '⚡ LOCATE HEROES',
              buttonColor: AppColors.spiderRed,
              textColor: Colors.white,
              subTextColor: const Color(0xFFFFD54F),
              bevelHighlight: const Color(0xFFFF5252),
              bevelShadow: const Color(0xFF7A0000),
              glowColor: Colors.transparent,
              icon: Icons.radar,
              isHeavyHaptic: false,
              onTap: onPingRadar,
            ),
          ),

          const SizedBox(width: 8),

          // ── 2. Spider-Man Deep Red Action Button: SPIDER-TRACER ────
          Expanded(
            child: _ComicPixelButton(
              title: 'SPIDER-TRACER',
              subtitle: '🕷️ UPDATE SPOT (3H)',
              buttonColor: const Color(0xFFB71C1C),
              textColor: Colors.white,
              subTextColor: Colors.white70,
              bevelHighlight: const Color(0xFFE53935),
              bevelShadow: const Color(0xFF5A0000),
              glowColor: Colors.transparent,
              icon: Icons.add_location_alt_rounded,
              isHeavyHaptic: true,
              onTap: onDropBeacon,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComicPixelButton extends StatefulWidget {
  const _ComicPixelButton({
    required this.title,
    required this.subtitle,
    required this.buttonColor,
    required this.textColor,
    required this.subTextColor,
    required this.bevelHighlight,
    required this.bevelShadow,
    required this.glowColor,
    required this.icon,
    required this.isHeavyHaptic,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color buttonColor;
  final Color textColor;
  final Color subTextColor;
  final Color bevelHighlight;
  final Color bevelShadow;
  final Color glowColor;
  final IconData icon;
  final bool isHeavyHaptic;
  final VoidCallback onTap;

  @override
  State<_ComicPixelButton> createState() => _ComicPixelButtonState();
}

class _ComicPixelButtonState extends State<_ComicPixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        if (widget.isHeavyHaptic) {
          HapticFeedback.heavyImpact();
        } else {
          HapticFeedback.mediumImpact();
        }
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        height: 52,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: widget.buttonColor,
          borderRadius: BorderRadius.circular(4),
          // Comic Book style thick black ink border
          border: Border.all(color: Colors.black, width: 2.2),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.8),
                    offset: const Offset(0, 1),
                    blurRadius: 0,
                  ),
                ]
              : [
                  // 3D Isometric Comic Ink Shadow
                  BoxShadow(
                    color: widget.bevelShadow,
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                  const BoxShadow(
                    color: Colors.black,
                    offset: Offset(0, 5),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Stack(
            children: [

              // ── Button Content ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Comic Icon Badge with black outline
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.textColor.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        widget.icon,
                        color: widget.textColor,
                        size: 16,
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Titles & Subtitles in Comic Pixel Typography
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: GoogleFonts.pressStart2p(
                              fontSize: 7.5,
                              color: widget.textColor,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.subtitle,
                            style: GoogleFonts.pressStart2p(
                              fontSize: 5.5,
                              color: widget.subTextColor,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
