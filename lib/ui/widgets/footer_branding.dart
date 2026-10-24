import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import 'cute_pixel_spidey_face.dart';

/// Gamified HUD Footer Console — Spidey Tracker Operative Terminal & Network Status.
class FooterBranding extends StatefulWidget {
  const FooterBranding({super.key});

  @override
  State<FooterBranding> createState() => _FooterBrandingState();
}

class _FooterBrandingState extends State<FooterBranding>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        border: Border(
          top: BorderSide(
            color: AppColors.neonBlue.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Main Gamified Terminal Row ──────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Spidey Operative Terminal OS
              Expanded(child: _spideyTerminalHUD()),

              const SizedBox(width: 12),

              // Right: Operative Rank & Telemetry
              _operativeStatusHUD(),
            ],
          ),

          const SizedBox(height: 10),

          // ── System Ticker Stats ────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.deepBlue.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: AppColors.neonBlue.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Text(
              AppStrings.tickerStats,
              textAlign: TextAlign.center,
              style: GoogleFonts.pressStart2p(
                fontSize: 5,
                color: AppColors.textLightBlue.withValues(alpha: 0.85),
                letterSpacing: 0.4,
              ),
            ),
          ),

          const SizedBox(height: 5),

          // ── Friendly Community Tagline ─────────────────────────
          Text(
            AppStrings.copyright,
            textAlign: TextAlign.center,
            style: GoogleFonts.pressStart2p(
              fontSize: 5,
              color: AppColors.textLightBlue.withValues(alpha: 0.5),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _spideyTerminalHUD() {
    return Row(
      children: [
        // Cute 2D Comic Spider-Man Face with Animated Eye Blinking near GRID OPERATIVE OS
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.darkNavy,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black,
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const CutePixelSpideyFace(
            size: 34,
            showGlow: false,
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SPIDEY TRACKER
              Text(
                AppStrings.systemTitle,
                style: GoogleFonts.pressStart2p(
                  fontSize: 9,
                  color: AppColors.textWhite,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              // GRID OPERATIVE OS
              Text(
                AppStrings.systemOS,
                style: GoogleFonts.pressStart2p(
                  fontSize: 6,
                  color: AppColors.neonBlue,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 3),
              // Blinking Live Sensor Indicator
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) {
                  return Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.greenAction.withValues(
                            alpha: 0.4 + 0.6 * _pulseCtrl.value,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.greenAction.withValues(
                                alpha: 0.8 * _pulseCtrl.value,
                              ),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        AppStrings.sensorsOnline,
                        style: GoogleFonts.pressStart2p(
                          fontSize: 5,
                          color: AppColors.greenAction,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _operativeStatusHUD() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.deepBlue.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.yellowButton.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            AppStrings.rankTitle,
            style: GoogleFonts.pressStart2p(
              fontSize: 5,
              color: AppColors.yellowButton,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            AppStrings.rankName,
            style: GoogleFonts.pressStart2p(
              fontSize: 7,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            AppStrings.satellite,
            style: GoogleFonts.pressStart2p(
              fontSize: 5,
              color: AppColors.textLightBlue.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
