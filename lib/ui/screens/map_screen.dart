import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../widgets/pixel_border_frame.dart';
import '../widgets/spidey_header.dart';
import '../widgets/spidey_map_view.dart';
import '../widgets/side_buttons.dart';
import '../widgets/bottom_ticker.dart';
import '../widgets/cta_buttons.dart';
import '../widgets/footer_branding.dart';
import '../widgets/share_spidey_sheet.dart';
import '../../providers/spot_notifier.dart';

/// Main map screen — assembles all widgets exactly as per reference image.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  @override
  void initState() {
    super.initState();
    // Lock to portrait
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // Full-screen immersive
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  void _onShareSpidey() {
    ShareSpideySheet.show(context);
  }

  void _onGreenButtonTap() {
    // Dismiss own spot
    ref.read(spotNotifierProvider.notifier).deleteMySpot();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.greenAction,
        content: Text(
          'SPOT REMOVED!',
          style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onRedButtonTap() {
    _onShareSpidey();
  }

  @override
  Widget build(BuildContext context) {
    // Show success snackbar
    ref.listen(spotNotifierProvider, (prev, next) {
      if (prev?.status != SpotStatus.success &&
          next.status == SpotStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.spiderRed,
            content: Text(
              AppStrings.spotSuccess,
              style:
                  GoogleFonts.pressStart2p(fontSize: 7, color: Colors.white),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.pixelBorderBg,
      body: SafeArea(
        child: PixelBorderFrame(
          child: Column(
            children: [
              // ── 1. Header ──────────────────────────────
              const SpideyHeader(),

              // ── 2. Map + side buttons ──────────────────
              Expanded(
                child: Row(
                  children: [
                    // Left ruler strip
                    SizedBox(
                      width: 48,
                      child: Column(
                        children: [
                          SideButtons(
                            onGreenTap: _onGreenButtonTap,
                            onRedTap: _onRedButtonTap,
                          ),
                        ],
                      ),
                    ),
                    // Map
                    const Expanded(child: SpideyMapView()),
                  ],
                ),
              ),

              // ── 3. Bottom ticker ──────────────────────
              BottomTicker(onShare: _onShareSpidey),

              // ── 4. CTA buttons ────────────────────────
              const CtaButtons(),

              // ── 5. Footer branding ────────────────────
              const FooterBranding(),
            ],
          ),
        ),
      ),
    );
  }
}
