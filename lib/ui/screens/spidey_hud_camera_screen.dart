import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/spidey_random_photos.dart';
import '../../providers/spot_notifier.dart';

/// Full-screen in-app Spider-Man Camera with First-Person (POV) Spider-Man gloved hand overlay,
/// interactive web-shooting animations ("THWIP!"), and immediate publishing to the multiverse.
class SpideyHudCameraScreen extends ConsumerStatefulWidget {
  const SpideyHudCameraScreen({
    super.key,
    required this.spideyName,
  });

  final String spideyName;

  static Future<bool?> open(BuildContext context, {required String spideyName}) {
    return Navigator.of(context).push<bool>(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => SpideyHudCameraScreen(spideyName: spideyName),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  ConsumerState<SpideyHudCameraScreen> createState() =>
      _SpideyHudCameraScreenState();
}

class _SpideyHudCameraScreenState extends ConsumerState<SpideyHudCameraScreen>
    with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isInit = false;
  String? _initError;

  // Captured snapshot or chosen preset
  XFile? _capturedPhoto;
  String? _remotePresetImageUrl;
  bool _isPublishing = false;
  String? _publishError;

  // Interactive Web-Shooter State
  bool _isWebShooting = false;
  Offset? _tapTarget;

  // HUD and controls
  final _headlineController = TextEditingController(text: '⚡ Spidey in Action!');
  FlashMode _flashMode = FlashMode.auto;

  late final AnimationController _hudScanCtrl;
  late final AnimationController _flashAnimCtrl;
  late final AnimationController _handIdleCtrl;
  late final AnimationController _webThrowCtrl;

  final List<String> _quickHeadlines = const [
    '⚡ Spidey in Action!',
    '🕸️ Web-Slinging Sighted!',
    '🏙️ Queens Rooftop Sighting!',
    '🚨 Multiverse Anomaly!',
  ];

  @override
  void initState() {
    super.initState();
    _hudScanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _flashAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _handIdleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _webThrowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _initError = 'No physical camera sensor detected.');
        return;
      }

      await _setupCameraController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      setState(() => _initError = 'Camera access error: $e');
    }
  }

  Future<void> _setupCameraController(CameraDescription camera) async {
    final prev = _cameraController;
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await prev?.dispose();
      await controller.initialize();
      await controller.setFlashMode(_flashMode);

      if (!mounted) return;
      setState(() {
        _cameraController = controller;
        _isInit = true;
        _initError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _initError = 'Could not start live camera feed: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _hudScanCtrl.dispose();
    _flashAnimCtrl.dispose();
    _handIdleCtrl.dispose();
    _webThrowCtrl.dispose();
    _headlineController.dispose();
    super.dispose();
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    HapticFeedback.selectionClick();
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_cameras[_selectedCameraIndex]);
  }

  Future<void> _cycleFlash() async {
    if (_cameraController == null) return;
    HapticFeedback.selectionClick();
    final modes = [FlashMode.auto, FlashMode.always, FlashMode.off];
    final nextIdx = (modes.indexOf(_flashMode) + 1) % modes.length;
    final nextMode = modes[nextIdx];
    try {
      await _cameraController!.setFlashMode(nextMode);
      setState(() => _flashMode = nextMode);
    } catch (_) {}
  }

  /// Shutter trigger: Shoots a web strand to the center target, flashes, and captures the evidence photo
  Future<void> _takeSnapshot() async {
    if (_isWebShooting) return;

    setState(() {
      _isWebShooting = true;
      _tapTarget = null;
    });

    try {
      HapticFeedback.heavyImpact();

      // Play high-velocity Web Throw Animation towards target
      await _webThrowCtrl.forward(from: 0.0);

      // Shutter flash effect: brief flash pulse
      _flashAnimCtrl.forward(from: 0.0).then((_) {
        if (mounted) _flashAnimCtrl.reverse();
      });
      HapticFeedback.mediumImpact();

      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final photo = await _cameraController!.takePicture();
        _webThrowCtrl.reset();
        _flashAnimCtrl.reset();
        setState(() {
          _capturedPhoto = photo;
          _remotePresetImageUrl = null;
          _publishError = null;
          _isWebShooting = false;
          _tapTarget = null;
        });
      } else {
        // Fallback for emulator without physical camera
        final preset = SpideyRandomPhotos.getRandomPreset();
        _webThrowCtrl.reset();
        _flashAnimCtrl.reset();
        setState(() {
          _capturedPhoto = null;
          _remotePresetImageUrl = preset['url'];
          _headlineController.text = preset['headline'] ?? '⚡ Spidey in Action!';
          _publishError = null;
          _isWebShooting = false;
          _tapTarget = null;
        });
      }
    } catch (e) {
      _flashAnimCtrl.reset();
      setState(() {
        _isWebShooting = false;
        _publishError = 'Capture error: $e';
      });
    }
  }

  /// Interactive Easter Egg: Tap anywhere on the live camera viewfinder to shoot a web net with "THWIP!"
  Future<void> _onViewfinderTap(Offset localPos) async {
    if (_capturedPhoto != null || _remotePresetImageUrl != null || _isWebShooting) return;

    setState(() {
      _isWebShooting = true;
      _tapTarget = localPos;
    });

    HapticFeedback.heavyImpact();
    await _webThrowCtrl.forward(from: 0.0);
    HapticFeedback.lightImpact();

    await Future.delayed(const Duration(milliseconds: 320));
    if (mounted) {
      await _webThrowCtrl.reverse();
      if (mounted) {
        _webThrowCtrl.reset();
        setState(() {
          _isWebShooting = false;
          _tapTarget = null;
        });
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      HapticFeedback.mediumImpact();
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        _webThrowCtrl.reset();
        setState(() {
          _capturedPhoto = picked;
          _remotePresetImageUrl = null;
          _publishError = null;
          _isWebShooting = false;
          _tapTarget = null;
        });
      }
    } catch (e) {
      setState(() => _publishError = 'Gallery error: $e');
    }
  }

  void _loadRandomPreset() {
    HapticFeedback.mediumImpact();
    final preset = SpideyRandomPhotos.getRandomPreset();
    _webThrowCtrl.reset();
    setState(() {
      _capturedPhoto = null;
      _remotePresetImageUrl = preset['url'];
      _headlineController.text = preset['headline'] ?? '⚡ Spidey Multiverse Sighting!';
      _publishError = null;
      _isWebShooting = false;
      _tapTarget = null;
    });
  }

  void _retake() {
    HapticFeedback.mediumImpact();
    _webThrowCtrl.reset();
    _flashAnimCtrl.reset();
    setState(() {
      _capturedPhoto = null;
      _remotePresetImageUrl = null;
      _publishError = null;
      _isWebShooting = false;
      _tapTarget = null;
    });
  }

  Future<void> _publishScoop() async {
    if (_capturedPhoto == null && _remotePresetImageUrl == null) return;

    setState(() {
      _isPublishing = true;
      _publishError = null;
    });

    HapticFeedback.heavyImpact();

    final cleanHeadline = _headlineController.text.trim().isEmpty
        ? 'DAILY BUGLE EXCLUSIVE SCOOP'
        : _headlineController.text.trim();

    bool success = false;
    if (_capturedPhoto != null) {
      success = await ref
          .read(spotNotifierProvider.notifier)
          .publishBugleSnapshot(
            imageFile: File(_capturedPhoto!.path),
            headline: cleanHeadline,
            nickname: widget.spideyName,
          );
    } else if (_remotePresetImageUrl != null) {
      success = await ref
          .read(spotNotifierProvider.notifier)
          .attachMultiversePhoto(
            imageUrl: _remotePresetImageUrl!,
            headline: cleanHeadline,
          );
    }

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final err = ref.read(spotNotifierProvider).errorMessage ??
          'Transmission failed. Please check network connection.';
      setState(() {
        _isPublishing = false;
        _publishError = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Live Camera Viewfinder or Frozen Snapshot ───────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _onViewfinderTap(details.localPosition),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_capturedPhoto != null)
                  Image.file(File(_capturedPhoto!.path), fit: BoxFit.cover)
                else if (_remotePresetImageUrl != null)
                  CachedNetworkImage(
                    imageUrl: _remotePresetImageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: const Color(0xFF070E1C),
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(color: AppColors.goldenYellow),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFF070E1C),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image, color: AppColors.spiderRed, size: 48),
                    ),
                  )
                else if (_isInit && _cameraController != null)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final previewSize = _cameraController!.value.previewSize;
                      if (previewSize == null) {
                        return CameraPreview(_cameraController!);
                      }
                      // On mobile portrait, camera sensor dimensions are inverted
                      final isPortrait = MediaQuery.of(context).orientation ==
                          Orientation.portrait;
                      final double sensorW =
                          isPortrait ? previewSize.height : previewSize.width;
                      final double sensorH =
                          isPortrait ? previewSize.width : previewSize.height;

                      return ClipRect(
                        child: OverflowBox(
                          maxWidth: double.infinity,
                          maxHeight: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: sensorW,
                              height: sensorH,
                              child: CameraPreview(_cameraController!),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                else
                  Container(
                    color: const Color(0xFF070E1C),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_off, color: AppColors.goldenYellow, size: 48),
                        const SizedBox(height: 14),
                        Text(
                          _initError ?? 'CALIBRATING IRON SPIDER SENSORS...',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 8,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: _pickFromGallery,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.deepBlue,
                                  border: Border.all(color: AppColors.neonBlue, width: 1.5),
                                ),
                                child: Text(
                                  '🖼️ GALLERY',
                                  style: GoogleFonts.pressStart2p(fontSize: 6.5, color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: _loadRandomPreset,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.spiderRed,
                                  border: Border.all(color: AppColors.goldenYellow, width: 1.5),
                                ),
                                child: Text(
                                  '🎲 RANDOM INTEL',
                                  style: GoogleFonts.pressStart2p(fontSize: 6.5, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── 2. SPIDER-MAN POV GLOVED HAND & INTERACTIVE WEB THROW OVERLAY ────
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([_hudScanCtrl, _handIdleCtrl, _webThrowCtrl]),
                builder: (_, __) {
                  return CustomPaint(
                    painter: _SpideyPovHandAndWebOverlayPainter(
                      scanProgress: _hudScanCtrl.value,
                      idleProgress: _handIdleCtrl.value,
                      webProgress: _webThrowCtrl.value,
                      isTargetLocked: _capturedPhoto != null || _remotePresetImageUrl != null,
                      tapTarget: _tapTarget,
                      hideHand: _capturedPhoto != null || _remotePresetImageUrl != null,
                    ),
                  );
                },
              ),
            ),
          ),

          // ── 3. Shutter Flash Effect Animation ───────────────────────
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _flashAnimCtrl,
              builder: (context, _) {
                if (_capturedPhoto != null ||
                    _remotePresetImageUrl != null ||
                    _flashAnimCtrl.value <= 0.01) {
                  return const SizedBox.shrink();
                }
                return Opacity(
                  opacity: _flashAnimCtrl.value.clamp(0.0, 1.0),
                  child: Container(color: Colors.white),
                );
              },
            ),
          ),

          // ── 4. Top Telemetry & HUD Navigation Bar ──────────────────
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    // Cut / Cancel Button
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141D30),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.goldenYellow, width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black54,
                              offset: Offset(2, 2),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('✖', style: TextStyle(color: Colors.white, fontSize: 13)),
                            const SizedBox(width: 5),
                            Text(
                              'CUT',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 6.5,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Spider-Man POV Status Pill
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xDD090D1A),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: AppColors.neonBlue, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _capturedPhoto != null
                                    ? AppColors.goldenYellow
                                    : AppColors.greenAction,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _capturedPhoto != null || _remotePresetImageUrl != null
                                    ? 'SCOOP EVIDENCE SECURED'
                                    : 'SPIDER-MAN POV // WEB-SHOOTER PRIMED',
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 6,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Flash Mode Toggle (only in live camera)
                    if (_capturedPhoto == null && _remotePresetImageUrl == null) ...[
                      GestureDetector(
                        onTap: _cycleFlash,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.neonBlue, width: 1.2),
                          ),
                          child: Icon(
                            _flashMode == FlashMode.auto
                                ? Icons.flash_auto
                                : _flashMode == FlashMode.always
                                    ? Icons.flash_on
                                    : Icons.flash_off,
                            color: AppColors.goldenYellow,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Camera Switch Toggle
                      if (_cameras.length > 1)
                        GestureDetector(
                          onTap: _switchCamera,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.neonBlue, width: 1.2),
                            ),
                            child: const Icon(
                              Icons.flip_camera_ios,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // ── 5. Bottom HUD Controls: Shutter Button OR Transmission Panel ─
          Align(
            alignment: Alignment.bottomCenter,
            child: (_capturedPhoto == null && _remotePresetImageUrl == null)
                ? _liveCameraBottomShutter()
                : _snapshotPublishPanel(context),
          ),
        ],
      ),
    );
  }

  /// Live arcade camera shutter button overlaid on the HUD with Gallery & Random options
  Widget _liveCameraBottomShutter() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22, left: 18, right: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'TAP SCREEN TO SLING WEBS  ■  SHUTTER TRAPS EVIDENCE (3H)',
              style: GoogleFonts.pressStart2p(
                fontSize: 5.5,
                color: AppColors.goldenYellow,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── 1. Device Gallery Picker Button ──
                GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C1628),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.neonBlue, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonBlue.withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.photo_library, color: AppColors.neonBlue, size: 20),
                        const SizedBox(height: 2),
                        Text(
                          'GALLERY',
                          style: GoogleFonts.pressStart2p(fontSize: 4.5, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── 2. Primary Spider-Web Shutter Trigger ──
                SpiderWebShutterButton(onPressed: _takeSnapshot),

                // ── 3. Random Multiverse Intel Preset Button ──
                GestureDetector(
                  onTap: _loadRandomPreset,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C1628),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.goldenYellow, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldenYellow.withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.casino_outlined, color: AppColors.goldenYellow, size: 20),
                        const SizedBox(height: 2),
                        Text(
                          'RANDOM',
                          style: GoogleFonts.pressStart2p(fontSize: 4.5, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Captured Photo Review & Scoop Transmission Panel
  Widget _snapshotPublishPanel(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xF2070E1C),
        border: const Border(
          top: BorderSide(color: AppColors.goldenYellow, width: 2.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldenYellow.withValues(alpha: 0.25),
            blurRadius: 20,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: 14,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('📸', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      'SCOOP INTEL READY',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 8,
                        color: AppColors.goldenYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _retake,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.spiderRed,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: Text(
                          '↺ RETAKE',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161F33),
                          border: Border.all(color: AppColors.goldenYellow, width: 1.2),
                        ),
                        child: Text(
                          '✖ CANCEL',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Headline Input
            Text(
              'BUGLE HEADLINE / INTEL REPORT:',
              style: GoogleFonts.pressStart2p(
                fontSize: 6.5,
                color: AppColors.textLightBlue,
              ),
            ),
            const SizedBox(height: 5),
            TextField(
              controller: _headlineController,
              style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white),
              maxLength: 45,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF0C1628),
                hintText: 'e.g. Spider-Man spotted on water tower!',
                hintStyle: GoogleFonts.pressStart2p(fontSize: 6, color: Colors.white38),
                counterStyle: GoogleFonts.pressStart2p(fontSize: 5, color: AppColors.textLightBlue),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.neonBlue, width: 1.2),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.goldenYellow, width: 1.5),
                ),
              ),
            ),

            // Quick Chips
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _quickHeadlines.map((chip) {
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _headlineController.text = chip);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1E36),
                      border: Border.all(
                        color: _headlineController.text == chip
                            ? AppColors.goldenYellow
                            : AppColors.neonBlue.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      chip,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 5,
                        color: _headlineController.text == chip
                            ? AppColors.goldenYellow
                            : AppColors.textLightBlue,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),

            // Vanish Timer: Synced to Spider Spot Lifetime (3h)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0C1628),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.goldenYellow.withValues(alpha: 0.6),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.goldenYellow, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SYNCED TO SPIDER SPOT LIFETIME (3H)',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 5.5,
                            color: AppColors.goldenYellow,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Evidence stays active until your marked location vanishes.',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 4.5,
                            color: AppColors.textLightBlue.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Error message
            if (_publishError != null) ...[
              Container(
                padding: const EdgeInsets.all(6),
                color: AppColors.spiderRedBg,
                child: Text(
                  _publishError!,
                  style: GoogleFonts.pressStart2p(fontSize: 6, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Publish Button
            GestureDetector(
              onTap: _isPublishing ? null : _publishScoop,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: _isPublishing ? Colors.grey[800] : AppColors.spiderRed,
                  border: Border.all(color: AppColors.goldenYellow, width: 2),
                ),
                alignment: Alignment.center,
                child: _isPublishing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'TRANSMITTING SCOOP TO MULTIVERSE...',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 6.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.flash_on, color: AppColors.goldenYellow, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'TRANSMIT SCOOP TO MULTIVERSE',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 7.5,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Arcade Comic Spider-Web Shutter Button with tactile bounce,
/// concentric silk web lines, center spider core, and energetic cyan pulse.
class SpiderWebShutterButton extends StatefulWidget {
  const SpiderWebShutterButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  State<SpiderWebShutterButton> createState() => _SpiderWebShutterButtonState();
}

class _SpiderWebShutterButtonState extends State<SpiderWebShutterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _isDown = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isDown = true);
        HapticFeedback.heavyImpact();
      },
      onTapUp: (_) {
        setState(() => _isDown = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isDown = false),
      child: AnimatedScale(
        scale: _isDown ? 0.91 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (context, _) {
            return CustomPaint(
              size: const Size(82, 82),
              painter: _SpiderWebShutterPainter(
                isPressed: _isDown,
                pulseT: _pulseCtrl.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpiderWebShutterPainter extends CustomPainter {
  const _SpiderWebShutterPainter({
    required this.isPressed,
    required this.pulseT,
  });

  final bool isPressed;
  final double pulseT;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final outerR = size.width / 2 - 2;

    // 1. Drop shadow
    canvas.drawCircle(
      Offset(cx, cy + 3),
      outerR,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // 2. Beveled Golden Yellow Arcade Rim
    final rimPaint = Paint()
      ..color = AppColors.goldenYellow
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerR, rimPaint);

    // Ink outline on rim
    canvas.drawCircle(
      center,
      outerR,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // 3. Deep Spider-Red Web Disc
    final innerR = outerR - 4.5;
    final discGradient = RadialGradient(
      center: const Alignment(-0.2, -0.3),
      colors: isPressed
          ? [const Color(0xFFFF5252), const Color(0xFFC62828)]
          : [const Color(0xFFE53935), const Color(0xFF8E0000)],
    );
    final discPaint = Paint()
      ..shader = discGradient.createShader(Rect.fromCircle(center: center, radius: innerR))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerR, discPaint);

    // 4. Concentric Spider-Web Geometry
    const numSpokes = 10;
    final webSpokePaint = Paint()
      ..color = Colors.white.withValues(alpha: isPressed ? 1.0 : 0.88)
      ..strokeWidth = isPressed ? 2.2 : 1.6
      ..strokeCap = StrokeCap.round;

    final webGlowPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: isPressed ? 0.9 : 0.45 * pulseT)
      ..strokeWidth = isPressed ? 4.5 : 3.0
      ..style = PaintingStyle.stroke;

    // Draw 10 Radial Spokes
    for (int i = 0; i < numSpokes; i++) {
      final angle = (i * 2 * pi / numSpokes) - (pi / 2);
      final spokeTip = Offset(cx + cos(angle) * (innerR - 1), cy + sin(angle) * (innerR - 1));
      canvas.drawLine(center, spokeTip, webGlowPaint);
      canvas.drawLine(center, spokeTip, webSpokePaint);
    }

    // Draw 3 Concentric Sagging Web Spiral Tiers
    const tiers = [0.38, 0.65, 0.90];
    for (final tierRatio in tiers) {
      final r = innerR * tierRatio;
      final ringPath = Path();

      for (int i = 0; i < numSpokes; i++) {
        final theta1 = (i * 2 * pi / numSpokes) - (pi / 2);
        final theta2 = (((i + 1) % numSpokes) * 2 * pi / numSpokes) - (pi / 2);

        final p1 = Offset(cx + cos(theta1) * r, cy + sin(theta1) * r);
        final p2 = Offset(cx + cos(theta2) * r, cy + sin(theta2) * r);

        final midTheta = theta1 + (2 * pi / numSpokes) / 2;
        final sagR = r * 0.84;
        final ctrl = Offset(cx + cos(midTheta) * sagR, cy + sin(midTheta) * sagR);

        if (i == 0) {
          ringPath.moveTo(p1.dx, p1.dy);
        }
        ringPath.quadraticBezierTo(ctrl.dx, ctrl.dy, p2.dx, p2.dy);

        // Silk intersection node
        canvas.drawCircle(p1, 1.8, Paint()..color = Colors.white);
      }
      ringPath.close();

      canvas.drawPath(ringPath, webGlowPaint);
      canvas.drawPath(ringPath, webSpokePaint);
    }

    // 5. Center Spider Insignia Core
    final coreR = innerR * 0.28;
    canvas.drawCircle(
      center,
      coreR,
      Paint()
        ..color = const Color(0xFF090D1A)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      coreR,
      Paint()
        ..color = isPressed ? AppColors.neonBlue : AppColors.goldenYellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Stylized Spider Icon in Center
    _drawCenterSpider(canvas, center, coreR * 0.72, isPressed);
  }

  void _drawCenterSpider(Canvas canvas, Offset center, double s, bool isPressed) {
    final spiderPaint = Paint()
      ..color = isPressed ? Colors.white : AppColors.goldenYellow
      ..style = PaintingStyle.fill;

    // Body & Head
    canvas.drawOval(
      Rect.fromCenter(center: Offset(center.dx, center.dy + s * 0.15), width: s * 0.65, height: s * 0.9),
      spiderPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - s * 0.4),
      s * 0.28,
      spiderPaint,
    );

    // 8 Legs
    final legPaint = Paint()
      ..color = isPressed ? Colors.white : AppColors.goldenYellow
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final legOffsets = [
      // Top 4 legs (reach up/out)
      [-s * 0.15, -s * 0.2, -s * 0.75, -s * 0.65, -s * 0.85, -s * 0.3],
      [s * 0.15, -s * 0.2, s * 0.75, -s * 0.65, s * 0.85, -s * 0.3],
      [-s * 0.2, 0.0, -s * 0.95, -s * 0.25, -s * 1.0, 0.0],
      [s * 0.2, 0.0, s * 0.95, -s * 0.25, s * 1.0, 0.0],
      // Bottom 4 legs (reach down/out)
      [-s * 0.2, s * 0.2, -s * 0.95, s * 0.5, -s * 0.75, s * 0.85],
      [s * 0.2, s * 0.2, s * 0.95, s * 0.5, s * 0.75, s * 0.85],
      [-s * 0.15, s * 0.35, -s * 0.7, s * 0.75, -s * 0.55, s * 1.0],
      [s * 0.15, s * 0.35, s * 0.7, s * 0.75, s * 0.55, s * 1.0],
    ];

    for (final l in legOffsets) {
      final path = Path()
        ..moveTo(center.dx + l[0], center.dy + l[1])
        ..lineTo(center.dx + l[2], center.dy + l[3])
        ..lineTo(center.dx + l[4], center.dy + l[5]);
      canvas.drawPath(path, legPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SpiderWebShutterPainter oldDelegate) =>
      oldDelegate.isPressed != isPressed || oldDelegate.pulseT != pulseT;
}

/// Ultra-Detailed Spider-Man POV Hand Overlay, Suit Honeycomb Weave, Knuckle Articulation,
/// Tactile Web-Shooter Trigger Depression, Braided Silk Filaments & Intricate Center Web Mesh
class _SpideyPovHandAndWebOverlayPainter extends CustomPainter {
  const _SpideyPovHandAndWebOverlayPainter({
    required this.scanProgress,
    required this.idleProgress,
    required this.webProgress,
    required this.isTargetLocked,
    this.tapTarget,
    required this.hideHand,
  });

  final double scanProgress;
  final double idleProgress;
  final double webProgress;
  final bool isTargetLocked;
  final Offset? tapTarget;
  final bool hideHand;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final targetPoint = tapTarget ?? Offset(cx, cy * 0.92);

    // ── 1. Corner Tech Brackets (Unobstructed, Clean Sci-Fi HUD) ────
    _drawCornerBrackets(canvas, w, h);

    // ── 2. Central Targeting Reticle (Only in Live Camera) ─────────
    if (!hideHand) {
      _drawTargetReticle(canvas, targetPoint);
    }

    // ── 3. Spider-Man POV Hand Anchor in Bottom-Right Corner ───────
    // Natural idle breathing bob
    final bobY = sin(idleProgress * pi) * 2.8;
    final bobX = cos(idleProgress * pi) * 1.5;

    // Snappy pneumatic recoil impulse on shoot
    final isRecoil = webProgress > 0.0 && webProgress < 0.45;
    final recoilProgress = isRecoil ? sin((webProgress / 0.45) * pi) : 0.0;
    final recoilX = recoilProgress * 14.0;
    final recoilY = recoilProgress * 20.0;

    // Tactile finger trigger depression on fire
    final isTriggerDown = webProgress > 0.0 && webProgress < 0.55;
    final triggerFlex = isTriggerDown ? (sin((webProgress / 0.55) * pi) * 6.0) : 0.0;

    final handOriginX = (w * 0.76) + bobX + recoilX;
    final handOriginY = (h * 0.82) + bobY + recoilY;
    final nozzlePoint = Offset(handOriginX - 4, handOriginY - 20);

    // Draw Spider-Man Hand only during live camera aiming
    if (!hideHand) {
      _drawSpideyHand(
        canvas,
        w,
        h,
        handOriginX,
        handOriginY,
        nozzlePoint,
        triggerFlex,
      );
    }

    // ── 4. Braided Silk Filament Stream & Intricate Web Mesh Animation ──
    if (!hideHand && webProgress > 0.0) {
      _drawWebThrow(canvas, w, h, nozzlePoint, targetPoint);
    }
  }

  void _drawCornerBrackets(Canvas canvas, double w, double h) {
    final bracketPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.65)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    const bLen = 22.0;
    const margin = 16.0;
    const topY = margin + 46.0;
    final bottomY = h - margin - 124.0;

    // Top-Left
    canvas.drawLine(const Offset(margin, topY), const Offset(margin + bLen, topY), bracketPaint);
    canvas.drawLine(const Offset(margin, topY), const Offset(margin, topY + bLen), bracketPaint);

    // Top-Right
    canvas.drawLine(Offset(w - margin, topY), Offset(w - margin - bLen, topY), bracketPaint);
    canvas.drawLine(Offset(w - margin, topY), Offset(w - margin, topY + bLen), bracketPaint);

    // Bottom-Left
    canvas.drawLine(Offset(margin, bottomY), Offset(margin + bLen, bottomY), bracketPaint);
    canvas.drawLine(Offset(margin, bottomY), Offset(margin, bottomY - bLen), bracketPaint);

    // Bottom-Right
    canvas.drawLine(Offset(w - margin, bottomY), Offset(w - margin - bLen, bottomY), bracketPaint);
    canvas.drawLine(Offset(w - margin, bottomY), Offset(w - margin, bottomY - bLen), bracketPaint);
  }

  void _drawTargetReticle(Canvas canvas, Offset center) {
    final color = isTargetLocked ? AppColors.goldenYellow : AppColors.neonBlue;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 1.4;

    // Crosshair ticks
    canvas.drawLine(Offset(center.dx - 18, center.dy), Offset(center.dx - 6, center.dy), paint);
    canvas.drawLine(Offset(center.dx + 6, center.dy), Offset(center.dx + 18, center.dy), paint);
    canvas.drawLine(Offset(center.dx, center.dy - 18), Offset(center.dx, center.dy - 6), paint);
    canvas.drawLine(Offset(center.dx, center.dy + 6), Offset(center.dx, center.dy + 18), paint);

    // Focal ring
    canvas.drawCircle(
      center,
      8.0,
      Paint()
        ..color = color.withValues(alpha: 0.65)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );

    // Scanning pulse ring
    final pulseR = 8.0 + (12.0 * scanProgress);
    canvas.drawCircle(
      center,
      pulseR,
      Paint()
        ..color = color.withValues(alpha: 0.40 * (1.0 - scanProgress))
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke,
    );
  }

  /// Draws Spider-Man's authentic gloved arm & hand in first-person POV
  /// with a unified anatomical hand silhouette, hexagonal fabric weave,
  /// natural corner entry, and animated trigger depression on the palm web-shooter!
  void _drawSpideyHand(
    Canvas canvas,
    double w,
    double h,
    double handX,
    double handY,
    Offset nozzle,
    double triggerFlex,
  ) {
    final inkBorder = Paint()
      ..color = const Color(0xFF0A0A0A)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final webLine = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final highlightPaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.55)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Wrist anchor points
    final wristLeft = Offset(handX - 32, handY + 16);
    final wristRight = Offset(handX + 32, handY - 10);

    // ── 1. Forearm Geometry (Smooth Natural Bottom-Right Entry) ──
    final armPath = Path()
      ..moveTo(wristLeft.dx, wristLeft.dy)
      ..quadraticBezierTo(handX - 10, (h + handY) / 2, handX + 40, h + 50)
      ..lineTo(w + 50, h + 50)
      ..lineTo(w + 50, handY + 40)
      ..quadraticBezierTo(w - 10, handY + 12, wristRight.dx, wristRight.dy)
      ..quadraticBezierTo(handX, handY + 6, wristLeft.dx, wristLeft.dy)
      ..close();

    const armGradient = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [
        Color(0xFF80070B),
        Color(0xFFD21E27),
        Color(0xFFE53935),
      ],
    );
    canvas.drawPath(
      armPath,
      Paint()
        ..shader = armGradient.createShader(Rect.fromLTRB(handX - 32, handY - 10, w + 50, h + 50))
        ..style = PaintingStyle.fill,
    );

    // Deep blue underside suit panel
    final bluePanel = Path()
      ..moveTo(handX + 12, handY + 2)
      ..lineTo(wristRight.dx, wristRight.dy)
      ..quadraticBezierTo(w - 10, handY + 12, w + 50, handY + 40)
      ..lineTo(w + 50, h + 50)
      ..lineTo(w - 10, h + 50)
      ..quadraticBezierTo(w - 30, handY + 50, handX + 12, handY + 2)
      ..close();

    const blueGradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Color(0xFF081630),
        Color(0xFF0F3168),
      ],
    );
    canvas.drawPath(
      bluePanel,
      Paint()
        ..shader = blueGradient.createShader(Rect.fromLTRB(handX + 10, handY, w + 50, h + 50))
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(bluePanel, inkBorder);
    canvas.drawPath(armPath, inkBorder);

    // Cyan piping line along suit seam
    canvas.drawLine(
      Offset(handX + 12, handY + 2),
      Offset(w - 10, h + 50),
      Paint()
        ..color = AppColors.neonBlue.withValues(alpha: 0.6)
        ..strokeWidth = 1.2,
    );

    // ── 2. Unified Hand Silhouette (Organic Human Contour) ───────
    // Fleshy palm, extended thumb, index finger, pinky, and wrist
    final handPath = Path()
      ..moveTo(wristLeft.dx, wristLeft.dy)
      // Thenar muscle (fleshy thumb base)
      ..quadraticBezierTo(handX - 44, handY + 4, handX - 40, handY - 12)
      // Thumb outer contour
      ..quadraticBezierTo(handX - 58, handY - 16, handX - 74, handY - 26)
      ..quadraticBezierTo(handX - 82, handY - 34, handX - 74, handY - 42)
      // Thumb inner contour returning to palm
      ..quadraticBezierTo(handX - 58, handY - 38, handX - 42, handY - 26)
      // Web space between thumb and index
      ..quadraticBezierTo(handX - 36, handY - 30, handX - 32, handY - 42)
      // Extended Index finger (pointing confidently towards crosshairs)
      ..quadraticBezierTo(handX - 36, handY - 76, handX - 42, handY - 116)
      ..quadraticBezierTo(handX - 40, handY - 126, handX - 28, handY - 124)
      ..quadraticBezierTo(handX - 16, handY - 88, handX - 12, handY - 52)
      // Finger valley between index & middle
      ..quadraticBezierTo(handX - 6, handY - 46, handX + 2, handY - 44)
      // Finger valley between ring & pinky
      ..quadraticBezierTo(handX + 16, handY - 42, handX + 24, handY - 40)
      // Extended Pinky finger
      ..quadraticBezierTo(handX + 40, handY - 64, handX + 54, handY - 90)
      ..quadraticBezierTo(handX + 62, handY - 94, handX + 66, handY - 84)
      ..quadraticBezierTo(handX + 50, handY - 56, handX + 40, handY - 24)
      // Hypothenar muscle to right wrist
      ..quadraticBezierTo(handX + 38, handY - 18, wristRight.dx, wristRight.dy)
      // Curved wrist cuff connecting across
      ..quadraticBezierTo(handX, handY + 6, wristLeft.dx, wristLeft.dy)
      ..close();

    const handGradient = RadialGradient(
      center: Alignment(-0.15, 0.1),
      radius: 0.95,
      colors: [
        Color(0xFFFF5252),
        Color(0xFFE53935),
        Color(0xFFB71C1C),
        Color(0xFF75080C),
      ],
    );
    canvas.drawPath(
      handPath,
      Paint()
        ..shader = handGradient.createShader(Rect.fromCenter(
          center: Offset(handX - 10, handY - 40),
          width: 160,
          height: 180,
        ))
        ..style = PaintingStyle.fill,
    );

    // ── 3. Honeycomb Fabric Weave on Glove ───────────────────────
    canvas.save();
    canvas.clipPath(handPath);
    final hexWeavePaint = Paint()
      ..color = const Color(0xFF5A0307).withValues(alpha: 0.30)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;

    const spacing = 11.0;
    for (double lx = handX - 120; lx < handX + 100; lx += spacing) {
      canvas.drawLine(Offset(lx, handY - 150), Offset(lx + 160, handY + 50), hexWeavePaint);
      canvas.drawLine(Offset(lx, handY + 50), Offset(lx + 160, handY - 150), hexWeavePaint);
    }
    canvas.restore();

    // Ink outline of hand
    canvas.drawPath(handPath, inkBorder);

    // ── 4. Web Lines on Glove ───────────────────────────────────
    // Longitudinal lines through fingers
    canvas.drawLine(Offset(handX - 42, handY - 26), Offset(handX - 74, handY - 42), webLine);
    canvas.drawLine(Offset(handX - 22, handY - 48), Offset(handX - 35, handY - 120), webLine);
    canvas.drawLine(Offset(handX + 32, handY - 32), Offset(handX + 60, handY - 88), webLine);
    // Knuckle creases
    canvas.drawLine(Offset(handX - 28, handY - 74), Offset(handX - 18, handY - 72), webLine);
    canvas.drawLine(Offset(handX - 34, handY - 96), Offset(handX - 24, handY - 94), webLine);
    canvas.drawLine(Offset(handX - 54, handY - 20), Offset(handX - 64, handY - 26), webLine);
    canvas.drawLine(Offset(handX + 44, handY - 52), Offset(handX + 54, handY - 48), webLine);
    // Specular highlight on index finger edge
    canvas.drawLine(
      Offset(handX - 36, handY - 60),
      Offset(handX - 40, handY - 110),
      highlightPaint,
    );

    // ── 5. Folded Middle & Ring Fingers (Curled onto Palm) ───────
    final flexY = triggerFlex;

    // Curled Middle Knuckle
    final middleFoldPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(handX - 16, handY - 46 + flexY, 20, 26),
        const Radius.circular(8),
      ));
    const fingerGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFF5252), Color(0xFFC62828)],
    );
    canvas.drawPath(
      middleFoldPath,
      Paint()
        ..shader = fingerGradient.createShader(Rect.fromLTWH(handX - 16, handY - 46, 20, 26))
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(middleFoldPath, inkBorder);
    canvas.drawLine(Offset(handX - 14, handY - 34 + flexY), Offset(handX + 2, handY - 34 + flexY), webLine);
    canvas.drawCircle(Offset(handX - 6, handY - 40 + flexY), 2.5, Paint()..color = const Color(0xFFFF8A80));

    // Curled Ring Knuckle
    final ringFoldPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(handX + 6, handY - 44 + flexY, 19, 25),
        const Radius.circular(8),
      ));
    canvas.drawPath(
      ringFoldPath,
      Paint()
        ..shader = fingerGradient.createShader(Rect.fromLTWH(handX + 6, handY - 44, 19, 25))
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(ringFoldPath, inkBorder);
    canvas.drawLine(Offset(handX + 8, handY - 32 + flexY), Offset(handX + 23, handY - 32 + flexY), webLine);
    canvas.drawCircle(Offset(handX + 16, handY - 38 + flexY), 2.5, Paint()..color = const Color(0xFFFF8A80));

    // ── 6. High-Tech Web-Shooter Base & Golden Nozzle ───────────
    final shooterPlate = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(handX - 4, handY - 4), width: 26, height: 18),
      const Radius.circular(5),
    );
    const shooterGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFCFD8DC),
        Color(0xFF78909C),
        Color(0xFF37474F),
      ],
    );
    canvas.drawRRect(
      shooterPlate,
      Paint()..shader = shooterGradient.createShader(shooterPlate.outerRect),
    );
    canvas.drawRRect(shooterPlate, inkBorder);

    // 4 Corner hex mounting micro-screws
    final screwPaint = Paint()..color = const Color(0xFF263238);
    canvas.drawCircle(Offset(handX - 14, handY - 10), 1.3, screwPaint);
    canvas.drawCircle(Offset(handX + 6, handY - 10), 1.3, screwPaint);
    canvas.drawCircle(Offset(handX - 14, handY + 2), 1.3, screwPaint);
    canvas.drawCircle(Offset(handX + 6, handY + 2), 1.3, screwPaint);

    // Tactile Red/Gold Trigger Toggle (Depresses on Fire)
    final triggerBar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(handX - 4, handY - 12 + flexY * 0.7),
        width: 14,
        height: 5,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(triggerBar, Paint()..color = const Color(0xFFFFD54F));
    canvas.drawRRect(triggerBar, inkBorder);

    // 4-pip Cyan Fluid Pressure LED Gauge
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(handX - 10 + (i * 4), handY),
        1.2,
        Paint()..color = AppColors.neonBlue,
      );
    }

    // ── 7. Golden Machined Spinneret Nozzle ─────────────────────
    // Golden outer brass ring
    canvas.drawCircle(nozzle, 6.5, Paint()..color = const Color(0xFFFFA000));
    canvas.drawCircle(nozzle, 5.0, Paint()..color = const Color(0xFFFFD54F));
    canvas.drawCircle(nozzle, 6.5, inkBorder);

    // Dark spinneret aperture with red diode
    canvas.drawCircle(nozzle, 3.2, Paint()..color = const Color(0xFF212121));
    canvas.drawCircle(nozzle, 1.8, Paint()..color = const Color(0xFFFF1744));

    // Primed neon halo
    canvas.drawCircle(
      nozzle,
      9.0,
      Paint()
        ..color = AppColors.neonBlue.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  /// High-velocity braided silk filament stream, 16-spoke expanding web mesh,
  /// concentric sagging catenary web rings, and comic "THWIP!" pop
  void _drawWebThrow(
    Canvas canvas,
    double w,
    double h,
    Offset nozzle,
    Offset target,
  ) {
    final streamT = (webProgress / 0.32).clamp(0.0, 1.0);
    final currentTip = Offset.lerp(
      nozzle,
      target,
      Curves.easeOutQuad.transform(streamT),
    )!;

    // Glowing cyan energetic silk aura
    final glowPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.70)
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Pure white high-tensile core
    final corePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // ── 1. Braided Silk Filament Strands ───────────────────────
    canvas.drawLine(nozzle, currentTip, glowPaint);
    canvas.drawLine(nozzle, currentTip, corePaint);

    // 3 Braided Helical Silk Filaments
    final strandPathA = Path();
    final strandPathB = Path();
    final strandPathC = Path();
    const steps = 24;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final pt = Offset.lerp(nozzle, currentTip, t)!;
      final normal = Offset(-(currentTip.dy - nozzle.dy), currentTip.dx - nozzle.dx);
      final len = normal.distance;
      if (len > 0) {
        final normUnit = Offset(normal.dx / len, normal.dy / len);
        final dispA = sin(t * 18 * pi) * 4.2;
        final dispB = sin(t * 18 * pi + 2.094) * 4.2;
        final dispC = sin(t * 18 * pi + 4.188) * 4.2;

        final ptA = Offset(pt.dx + normUnit.dx * dispA, pt.dy + normUnit.dy * dispA);
        final ptB = Offset(pt.dx + normUnit.dx * dispB, pt.dy + normUnit.dy * dispB);
        final ptC = Offset(pt.dx + normUnit.dx * dispC, pt.dy + normUnit.dy * dispC);

        if (i == 0) {
          strandPathA.moveTo(ptA.dx, ptA.dy);
          strandPathB.moveTo(ptB.dx, ptB.dy);
          strandPathC.moveTo(ptC.dx, ptC.dy);
        } else {
          strandPathA.lineTo(ptA.dx, ptA.dy);
          strandPathB.lineTo(ptB.dx, ptB.dy);
          strandPathC.lineTo(ptC.dx, ptC.dy);
        }
      }
    }

    final braidPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    canvas.drawPath(strandPathA, braidPaint);
    canvas.drawPath(strandPathB, braidPaint);
    canvas.drawPath(strandPathC, braidPaint);

    // Muzzle blast flare & spark particles at nozzle
    if (streamT < 0.95) {
      final flashRadius = 18.0 * (1.0 - streamT);
      canvas.drawCircle(nozzle, flashRadius, Paint()..color = Colors.white);
      canvas.drawCircle(
        nozzle,
        flashRadius * 1.8,
        Paint()
          ..color = AppColors.goldenYellow.withValues(alpha: 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      // Spark particles
      for (int i = 0; i < 6; i++) {
        final spAngle = (i * 2 * pi / 6) + (webProgress * 12);
        final spDist = flashRadius * 1.5;
        final spPt = Offset(nozzle.dx + cos(spAngle) * spDist, nozzle.dy + sin(spAngle) * spDist);
        canvas.drawCircle(spPt, 2.0, Paint()..color = AppColors.goldenYellow);
      }
    }

    // ── 2. Expanding Authentic Spider-Web Mesh (0.25 to 1.0) ─
    if (webProgress > 0.25) {
      final netT = ((webProgress - 0.25) / 0.50).clamp(0.0, 1.0);
      final netRadius = Curves.easeOutBack.transform(netT) * (w * 0.44);

      // Damped elastic spring oscillation on impact
      final dampT = (webProgress - 0.25) / 0.75;
      final springVibe = sin(dampT * 10 * pi) * exp(-dampT * 4) * 4.0;
      final finalRadius = (netRadius + springVibe).clamp(0.0, w * 0.5);

      if (finalRadius > 2.0) {
        // Authentic 8-Spoke spider web mesh matching the dashboard web radar!
        const numSpokes = 8;
        const numTiers = 4;

        final netSpokePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.88)
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

        final netGlowPaint = Paint()
          ..color = AppColors.neonBlue.withValues(alpha: 0.45)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

        final outerRimPaint = Paint()
          ..color = AppColors.neonBlue.withValues(alpha: 0.80)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

        final webRingPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.70)
          ..strokeWidth = 1.05
          ..style = PaintingStyle.stroke;

        final nodePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;

        // 1. Draw 8 Structural Spokes with gentle natural organic curves (not stiff lines)
        for (int i = 0; i < numSpokes; i++) {
          final angle = (i * 2 * pi / numSpokes) - (pi / 2);
          final spokeEnd = Offset(
            target.dx + cos(angle) * finalRadius,
            target.dy + sin(angle) * finalRadius,
          );

          // Subtle organic curve: real spider silk flexes naturally under tension
          final midDist = finalRadius * 0.50;
          final curveAngle = angle + 0.06 * ((i % 2 == 0) ? 1.0 : -0.7);
          final ctrlSpoke = Offset(
            target.dx + cos(curveAngle) * midDist,
            target.dy + sin(curveAngle) * midDist,
          );

          final spokePath = Path()
            ..moveTo(target.dx, target.dy)
            ..quadraticBezierTo(ctrlSpoke.dx, ctrlSpoke.dy, spokeEnd.dx, spokeEnd.dy);

          canvas.drawPath(spokePath, netGlowPaint);
          canvas.drawPath(spokePath, netSpokePaint);

          // Outer perimeter anchor splat pins
          canvas.drawCircle(spokeEnd, 2.5, nodePaint);
          canvas.drawCircle(
            spokeEnd,
            4.2,
            Paint()
              ..color = AppColors.neonBlue.withValues(alpha: 0.4)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );

          // Micro anchor fork strands sticking out to anchor onto the screen/world
          final forkL = Offset(spokeEnd.dx + cos(angle - 0.35) * 6.0, spokeEnd.dy + sin(angle - 0.35) * 6.0);
          final forkR = Offset(spokeEnd.dx + cos(angle + 0.35) * 6.0, spokeEnd.dy + sin(angle + 0.35) * 6.0);
          final anchorPaint = Paint()
            ..color = Colors.white.withValues(alpha: 0.65)
            ..strokeWidth = 1.0;
          canvas.drawLine(spokeEnd, forkL, anchorPaint);
          canvas.drawLine(spokeEnd, forkR, anchorPaint);
        }

        // 2. Concentric Sagging Catenary Web Rings (matching dashboard top-right web radar)
        for (int tier = 1; tier <= numTiers; tier++) {
          final isOuter = tier == numTiers;
          final r = finalRadius * (tier / numTiers);
          final ringPath = Path();

          for (int j = 0; j <= numSpokes; j++) {
            final angle = (j * 2 * pi / numSpokes) - (pi / 2);
            final px = target.dx + cos(angle) * r;
            final py = target.dy + sin(angle) * r;

            if (j == 0) {
              ringPath.moveTo(px, py);
            } else {
              final prevAngle = ((j - 1) * 2 * pi / numSpokes) - (pi / 2);
              final midAngle = (prevAngle + angle) / 2;
              // Authentic catenary inward curve sag (0.91)
              final sagR = r * 0.91;
              final ctrlX = target.dx + sagR * cos(midAngle);
              final ctrlY = target.dy + sagR * sin(midAngle);
              ringPath.quadraticBezierTo(ctrlX, ctrlY, px, py);
            }

            // Silk intersection knot (small and clean, avoiding any solid white clutter)
            if (finalRadius > 20.0 && j < numSpokes) {
              canvas.drawCircle(Offset(px, py), 1.5, nodePaint);
            }
          }
          ringPath.close();

          if (isOuter) {
            canvas.drawPath(ringPath, outerRimPaint);
            canvas.drawPath(ringPath, netSpokePaint);
          } else {
            canvas.drawPath(ringPath, netGlowPaint);
            canvas.drawPath(ringPath, webRingPaint);
          }
        }

        // 3. Central Web Spinneret Core Node
        canvas.drawCircle(target, 3.2, nodePaint);
        canvas.drawCircle(target, 1.8, Paint()..color = AppColors.neonBlue);
      }
    }

    // ── 3. Comic "THWIP!" Burst (0.12 to 0.82) ────────────────
    if (webProgress >= 0.12 && webProgress <= 0.82) {
      final burstT = sin(((webProgress - 0.12) / 0.70) * pi).clamp(0.0, 1.0);
      final burstScale = Curves.elasticOut.transform(burstT);

      final burstCenter = Offset(nozzle.dx - 36, nozzle.dy - 56);
      _drawThwipBurst(canvas, burstCenter, burstScale);
    }
  }

  void _drawThwipBurst(Canvas canvas, Offset center, double scale) {
    if (scale <= 0.05) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // 14-Point Comic Starburst Polygon
    final starPath = Path();
    const points = 14;
    const outerR = 34.0;
    const innerR = 18.0;

    for (int i = 0; i < points * 2; i++) {
      final angle = (i * pi / points) - (pi / 2);
      final r = i.isEven ? outerR : innerR;
      final x = cos(angle) * r;
      final y = sin(angle) * r;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();

    // Fill comic golden yellow
    canvas.drawPath(
      starPath,
      Paint()
        ..color = AppColors.goldenYellow
        ..style = PaintingStyle.fill,
    );

    // Black ink outline
    canvas.drawPath(
      starPath,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );

    // "THWIP!" comic typography
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'THWIP!',
        style: GoogleFonts.pressStart2p(
          fontSize: 7.5,
          color: AppColors.spiderRed,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 0),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpideyPovHandAndWebOverlayPainter oldDelegate) =>
      oldDelegate.scanProgress != scanProgress ||
      oldDelegate.idleProgress != idleProgress ||
      oldDelegate.webProgress != webProgress ||
      oldDelegate.isTargetLocked != isTargetLocked ||
      oldDelegate.tapTarget != tapTarget ||
      oldDelegate.hideHand != hideHand;
}
