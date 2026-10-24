import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../providers/spot_notifier.dart';
import '../widgets/bottom_ticker.dart';
import '../widgets/cta_buttons.dart';
import '../widgets/footer_branding.dart';
import '../widgets/hanging_mini_spidey.dart';
import '../widgets/pixel_border_frame.dart';
import '../widgets/spidey_header.dart';
import '../widgets/spidey_identity_dialog.dart';
import '../widgets/spidey_map_view.dart';

/// Main map screen — Multiverse Spider-Radar with live operative tracking,
/// mandatory Spidey alias onboarding, and high-accuracy beacon refreshing.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  bool _isHangingSpidey = false;

  @override
  void initState() {
    super.initState();
    // Lock to portrait
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // Full-screen immersive
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Check Spidey Multiverse Identity after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndInitIdentity();
    });
  }

  Future<void> _checkAndInitIdentity() async {
    final profileService = ref.read(spideyProfileServiceProvider);
    final savedName = await profileService.getSpideyName();

    if (savedName == null || savedName.trim().isEmpty) {
      if (!mounted) return;
      // Prompt mandatory Spidey Name Dialog
      final enteredName = await SpideyIdentityDialog.show(
        context,
        isMandatory: true,
      );
      if (enteredName != null && enteredName.trim().isNotEmpty) {
        ref.read(userSpideyNameProvider.notifier).state = enteredName.trim();
        // Auto-broadcast initial location onto map
        await _autoBroadcastInitialLocation(enteredName.trim());
      }
    } else {
      ref.read(userSpideyNameProvider.notifier).state = savedName.trim();
      // Auto-broadcast initial location onto map
      await _autoBroadcastInitialLocation(savedName.trim());
    }
  }

  Future<void> _autoBroadcastInitialLocation(String name) async {
    await ref
        .read(spotNotifierProvider.notifier)
        .autoBroadcastInitialLocation(nickname: name);
  }

  Future<void> _openChangeIdentityDialog() async {
    final current = ref.read(userSpideyNameProvider);
    final newName = await SpideyIdentityDialog.show(
      context,
      currentName: current,
      isMandatory: false,
    );
    if (newName != null && newName.trim().isNotEmpty) {
      ref.read(userSpideyNameProvider.notifier).state = newName.trim();
      // Update active beacon on map with new name
      await _onDropAccurateBeacon();
    }
  }

  /// High-accuracy beacon update on every click (vanishes older spot, updates fresh one)
  Future<void> _onDropAccurateBeacon() async {
    HapticFeedback.heavyImpact();

    var spideyName = ref.read(userSpideyNameProvider);
    if (spideyName.trim().isEmpty) {
      final entered = await SpideyIdentityDialog.show(context, isMandatory: true);
      if (entered == null || entered.trim().isEmpty) return;
      spideyName = entered.trim();
      ref.read(userSpideyNameProvider.notifier).state = spideyName;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.deepBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppColors.spiderRed, width: 2),
        ),
        content: Row(
          children: [
            const Text('🕷️', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'ACQUIRING GPS LOCK...\nDEPLOYING SPIDER-TRACER TO GRID.',
                style: GoogleFonts.pressStart2p(
                  fontSize: 7,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 1600),
      ),
    );

    // Call notifier to replace existing spot with fresh accurate coordinates
    await ref.read(spotNotifierProvider.notifier).shareSpidey(
          nickname: spideyName,
          replaceExisting: true,
        );
  }

  Future<void> _onPingRadar() async {
    // 1. Double pulse tactile haptics (Spider-Sense tingling!)
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.mediumImpact();

    // 2. Trigger Spidey Sense camera focus in SpideyMapView
    ref.read(spideySenseTriggerProvider.notifier).state++;

    // 3. Show authentic comic Spidey Sense feedback
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.deepBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppColors.spiderRed, width: 2),
        ),
        content: Row(
          children: [
            const Text('⚡', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SPIDEY SENSE TINGLING!',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 8,
                      color: AppColors.spiderRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'FOCUSING MAP ON LOCAL SECTOR TO LOCATE HEROES...',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 6,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 2200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spideyName = ref.watch(userSpideyNameProvider);

    // Listen to spot status changes for user feedback
    ref.listen(spotNotifierProvider, (prev, next) {
      if (prev?.status != SpotStatus.success &&
          next.status == SpotStatus.success) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.spiderRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: const BorderSide(color: Colors.white, width: 1),
            ),
            content: Row(
              children: [
                const Text('🕸️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'BEACON ACCURATELY DEPLOYED!\nLIVE AS: $spideyName',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 7,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      } else if (prev?.status != SpotStatus.error &&
          next.status == SpotStatus.error &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.darkNavy,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: const BorderSide(color: AppColors.spiderRed, width: 1.5),
            ),
            content: Text(
              next.errorMessage!,
              style: GoogleFonts.pressStart2p(fontSize: 7, color: Colors.white),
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
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  // ── 1. Top Header with detailed Spider eyes & alias ────
                  SpideyHeader(
                    spideyName: spideyName,
                    onChangeIdentity: _openChangeIdentityDialog,
                    onToggleHangingSpidey: () {
                      setState(() => _isHangingSpidey = !_isHangingSpidey);
                    },
                    isSpideyHanging: _isHangingSpidey,
                  ),

                  // ── 2. Interactive Mapbox View (Symmetrical Edge-to-Edge) ──
                  const Expanded(
                    child: SpideyMapView(),
                  ),

                  // ── 3. Bottom Explanatory Multiverse Ticker ────────────
                  BottomTicker(onShare: _onPingRadar),

                  // ── 4. Tactile Arcade Dual Action Buttons ──────────────
                  CtaButtons(
                    onPingRadar: _onPingRadar,
                    onDropBeacon: _onDropAccurateBeacon,
                  ),

                  // ── 5. Gamified Spidey Tracker OS Terminal Footer ──────
                  const FooterBranding(),
                ],
              ),

              // ── 6. Upside-Down Hanging Mini Spider-Man on Web String ─
              HangingMiniSpidey(
                isHanging: _isHangingSpidey,
                onToggle: () {
                  setState(() => _isHangingSpidey = !_isHangingSpidey);
                },
                anchorX: 29.0,
                anchorY: 48.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
