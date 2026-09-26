import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// Footer branding section — Spider-Man: Brand New Day + Samsung Galaxy logos.
class FooterBranding extends StatelessWidget {
  const FooterBranding({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.darkNavy,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        children: [
          // ── Main branding row ──────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Spider-Man branding
              Expanded(child: _spiderManBranding()),
              // Samsung branding
              _samsungBranding(),
            ],
          ),
          const SizedBox(height: 10),
          // ── Footer links ──────────────────────────────
          Text(
            AppStrings.footer,
            textAlign: TextAlign.center,
            style: GoogleFonts.pressStart2p(
              fontSize: 5,
              color: AppColors.textLightBlue.withOpacity(0.7),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.copyright,
            textAlign: TextAlign.center,
            style: GoogleFonts.pressStart2p(
              fontSize: 5,
              color: AppColors.textLightBlue.withOpacity(0.5),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _spiderManBranding() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // MARVEL STUDIOS
        Text(
          'MARVEL STUDIOS',
          style: GoogleFonts.oswald(
            fontSize: 8,
            color: AppColors.spiderRed,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 2),
        // SPIDER-MAN
        Text(
          'SPIDER-MAN',
          style: GoogleFonts.oswald(
            fontSize: 22,
            color: AppColors.spiderRed,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            height: 1,
          ),
        ),
        // BRAND NEW DAY
        Text(
          'BRAND NEW DAY',
          style: GoogleFonts.oswald(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        // NOW PLAYING
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          color: AppColors.spiderRed,
          child: Text(
            AppStrings.nowPlaying,
            style: GoogleFonts.pressStart2p(
              fontSize: 7,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _samsungBranding() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          AppStrings.poweredBy,
          style: GoogleFonts.inter(
            fontSize: 9,
            color: AppColors.textLightBlue.withOpacity(0.7),
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Samsung',
          style: GoogleFonts.inter(
            fontSize: 16,
            color: AppColors.textWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Galaxy',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textLightBlue,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
