import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../providers/spot_notifier.dart';
import '../widgets/bottom_ticker.dart';
import 'spidey_hud_camera_screen.dart';
import '../widgets/cta_buttons.dart';
import '../widgets/footer_branding.dart';
import '../widgets/gps_needed_card.dart';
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

class _MapScreenState extends ConsumerState<MapScreen>
    with WidgetsBindingObserver {
  bool _isHangingSpidey = false;
  bool _dismissedGpsWarning = false;
  bool _hasAutoDroppedSpidey = false;
  StreamSubscription<ServiceStatus>? _gpsStatusSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Lock to portrait
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // Full-screen immersive
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Listen to GPS hardware toggle events (native only, unsupported on Web)
    if (!kIsWeb) {
      _gpsStatusSub = ref
          .read(locationServiceProvider)
          .serviceStatusStream
          .listen((status) {
        if (status == ServiceStatus.enabled) {
          _onGpsBecameActive();
        }
      });
    }

    // Check Spidey Multiverse Identity after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndInitIdentity();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gpsStatusSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkGpsAndAutoResolve();
    }
  }

  Future<void> _checkGpsAndAutoResolve() async {
    final locationSvc = ref.read(locationServiceProvider);
    final isReady = await locationSvc.isGpsReady();
    if (isReady && mounted) {
      _onGpsBecameActive();
    }
  }

  Future<void> _onGpsBecameActive() async {
    if (!mounted) return;
    // 1. Immediately close GPS warning card
    setState(() => _dismissedGpsWarning = true);
    ref.read(spotNotifierProvider.notifier).clearGpsNeeded();

    // 2. Lock current coordinates
    final alias = ref.read(userSpideyNameProvider);
    await ref
        .read(spotNotifierProvider.notifier)
        .autoMarkInitialLocationOnAppOpen(nickname: alias);

    // 3. Drop hanging mini Spider-Man after a short delay (2.5 seconds)
    _triggerSpideyDrop(delayMs: 2500);
  }

  void _triggerSpideyDrop({int delayMs = 1200}) {
    if (_hasAutoDroppedSpidey) return;
    _hasAutoDroppedSpidey = true;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted && !_isHangingSpidey) {
        setState(() {
          _isHangingSpidey = true;
        });
      }
    });
  }

  Future<void> _checkAndInitIdentity() async {
    final profileService = ref.read(spideyProfileServiceProvider);
    final savedName = await profileService.getSpideyName();

    String alias = savedName ?? '';
    if (alias.trim().isEmpty) {
      if (!mounted) return;
      // Prompt Spidey Name Dialog
      final enteredName = await SpideyIdentityDialog.show(
        context,
        isMandatory: false,
      );
      if (enteredName != null && enteredName.trim().isNotEmpty) {
        alias = enteredName.trim();
        ref.read(userSpideyNameProvider.notifier).state = alias;
      } else {
        alias = 'Peter Parker (Earth-616)';
        ref.read(userSpideyNameProvider.notifier).state = alias;
      }
    } else {
      ref.read(userSpideyNameProvider.notifier).state = alias.trim();
    }

    // Auto-mark current location on app open as soon as GPS is ready (valid for 3 hours)
    await _autoMarkCurrentLocation(alias);

    // If GPS is already ready and no GPS card is shown, schedule drop
    if (mounted) {
      final spotState = ref.read(spotNotifierProvider);
      if (!spotState.isGpsNeeded) {
        _triggerSpideyDrop(delayMs: 1800);
      }
    }
  }

  Future<void> _autoMarkCurrentLocation(String name) async {
    await ref
        .read(spotNotifierProvider.notifier)
        .autoMarkInitialLocationOnAppOpen(nickname: name);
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

  /// High-accuracy beacon update on every click (updates position, resets 3-hr expiry, preserves image)
  Future<void> _onDropAccurateBeacon() async {
    HapticFeedback.heavyImpact();

    var spideyName = ref.read(userSpideyNameProvider);
    if (spideyName.trim().isEmpty) {
      final entered = await SpideyIdentityDialog.show(context, isMandatory: false);
      spideyName = (entered != null && entered.trim().isNotEmpty)
          ? entered.trim()
          : 'Peter Parker (Earth-616)';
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
                'UPDATING GPS COORDS...\nRELOCATING SPIDER-TRACER (ACTIVE 3H).',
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

    // Call notifier to update location to fresh coordinates and refresh 3-hour expiry
    await ref.read(spotNotifierProvider.notifier).updateLocationOnMove(
          nickname: spideyName,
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

  Future<void> _onBugleSnapshot() async {
    final spideyName = ref.read(userSpideyNameProvider);
    HapticFeedback.heavyImpact();
    final published = await SpideyHudCameraScreen.open(
      context,
      spideyName: spideyName,
    );

    if (published == true && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF070E1C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: AppColors.goldenYellow, width: 2),
          ),
          content: Row(
            children: [
              const Text('📸', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DAILY BUGLE SCOOP PUBLISHED!',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 8,
                        color: AppColors.goldenYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'ALLIES ACROSS THE MULTIVERSE CAN VIEW YOUR SNAPSHOT BEFORE IT VANISHES.',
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
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spideyName = ref.watch(userSpideyNameProvider);
    final spotState = ref.watch(spotNotifierProvider);

    // Listen to spot status changes for user feedback & GPS activation
    ref.listen(spotNotifierProvider, (prev, next) {
      // Trigger hanging Spider-Man drop once GPS becomes active and user is on screen
      if (!_hasAutoDroppedSpidey &&
          !next.isGpsNeeded &&
          (next.myActiveSpot != null || next.status == SpotStatus.success)) {
        _triggerSpideyDrop(delayMs: 1400);
      }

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
                    'SPIDER-TRACER ACTIVE (3H)!\nCOORDS LOCKED • $spideyName',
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
                  BottomTicker(
                    onBugleSnap: _onBugleSnapshot,
                  ),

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

              // ── 7. Center Warning Message when GPS is needed ────────
              if (spotState.isGpsNeeded && !_dismissedGpsWarning)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.65),
                    alignment: Alignment.center,
                    child: GpsNeededCard(
                      isLoading: spotState.status == SpotStatus.loading,
                      onActivate: () async {
                        final success = await ref
                            .read(spotNotifierProvider.notifier)
                            .activateGpsAndMarkSpot(nickname: spideyName);
                        if (mounted) {
                          if (success) {
                            setState(() => _dismissedGpsWarning = true);
                            _triggerSpideyDrop(delayMs: 2500);
                          } else {
                            final isReady = await ref
                                .read(locationServiceProvider)
                                .isGpsReady();
                            if (isReady) {
                              _onGpsBecameActive();
                            }
                          }
                        }
                      },
                      onDismiss: () {
                        setState(() => _dismissedGpsWarning = true);
                        _triggerSpideyDrop(delayMs: 2000);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
