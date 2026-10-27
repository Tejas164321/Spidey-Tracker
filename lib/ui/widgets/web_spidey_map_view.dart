import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/spot_model.dart';
import 'spidey_avatar_badge.dart';
import 'spider_web_radar.dart';

/// Web-compatible interactive multiverse radar map for Spider-Man operatives.
/// Replaces the native mobile Mapbox platform view when running on browsers.
class WebSpideyMapView extends StatefulWidget {
  const WebSpideyMapView({
    super.key,
    required this.spots,
    required this.myUid,
    required this.onSpotTap,
  });

  final List<SpotModel> spots;
  final String? myUid;
  final void Function(SpotModel spot) onSpotTap;

  @override
  State<WebSpideyMapView> createState() => _WebSpideyMapViewState();
}

class _WebSpideyMapViewState extends State<WebSpideyMapView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepCtrl;
  final TransformationController _transformCtrl = TransformationController();

  double _zoomScale = 1.0;

  // Fallback demo spots if Firestore is empty or keys not yet provided
  static final List<SpotModel> _demoSpots = [
    SpotModel(
      id: 'demo_peter_616',
      userId: 'spidey_616',
      nickname: 'Peter Parker (Earth-616)',
      latitude: 19.0760,
      longitude: 72.8777,
      imageUrl: null,
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      expiresAt: DateTime.now().add(const Duration(hours: 3, minutes: 35)),
      city: 'Queens, NYC (Earth-616)',
    ),
    SpotModel(
      id: 'demo_miles_1610',
      userId: 'miles_1610',
      nickname: 'Miles Morales (Earth-1610)',
      latitude: 19.0820,
      longitude: 72.8850,
      imageUrl: null,
      createdAt: DateTime.now().subtract(const Duration(minutes: 50)),
      expiresAt: DateTime.now().add(const Duration(hours: 2, minutes: 40)),
      city: 'Brooklyn (Earth-1610)',
    ),
    SpotModel(
      id: 'demo_gwen_65',
      userId: 'gwen_65',
      nickname: 'Ghost-Spider (Earth-65)',
      latitude: 19.0710,
      longitude: 72.8690,
      imageUrl: null,
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      expiresAt: DateTime.now().add(const Duration(hours: 3, minutes: 50)),
      city: 'Manhattan (Earth-65)',
    ),
    SpotModel(
      id: 'demo_miguel_2099',
      userId: 'miguel_2099',
      nickname: 'Spider-Man 2099 (Nueva York)',
      latitude: 19.0890,
      longitude: 72.8650,
      imageUrl: null,
      createdAt: DateTime.now().subtract(const Duration(minutes: 75)),
      expiresAt: DateTime.now().add(const Duration(hours: 2, minutes: 15)),
      city: 'Nueva York (Earth-928)',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _sweepCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _sweepCtrl.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  void _zoomIn() {
    setState(() {
      _zoomScale = (_zoomScale * 1.25).clamp(0.6, 2.5);
      _transformCtrl.value = Matrix4.identity()..scale(_zoomScale);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomScale = (_zoomScale / 1.25).clamp(0.6, 2.5);
      _transformCtrl.value = Matrix4.identity()..scale(_zoomScale);
    });
  }

  void _recenter() {
    setState(() {
      _zoomScale = 1.0;
      _transformCtrl.value = Matrix4.identity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSpots = widget.spots.isNotEmpty ? widget.spots : _demoSpots;

    return Container(
      color: const Color(0xFF040914),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Interactive Radar Canvas (Pan & Zoom) ──────────────────────────
          InteractiveViewer(
            transformationController: _transformCtrl,
            minScale: 0.5,
            maxScale: 3.0,
            boundaryMargin: const EdgeInsets.all(500),
            child: Center(
              child: SizedBox(
                width: 900,
                height: 900,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Animated Radar Background
                    AnimatedBuilder(
                      animation: _sweepCtrl,
                      builder: (context, _) {
                        return CustomPaint(
                          size: const Size(900, 900),
                          painter: _WebRadarBackgroundPainter(
                            sweepAngle: _sweepCtrl.value * 2 * math.pi,
                          ),
                        );
                      },
                    ),

                    // Plot Spidey Spots as Pins on Radar
                    ...effectiveSpots.map((spot) {
                      return _buildSpotPin(spot);
                    }),

                    // Center Operative Beacon (You)
                    _buildCenterBeacon(),
                  ],
                ),
              ),
            ),
          ),

          // ── Top Terminal Banner ──────────────────────────────────────────
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xCC050E20),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.neonBlue.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonBlue.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF00FF66),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'MULTIVERSE RADAR // ${effectiveSpots.length} OPERATIVES',
                        style: GoogleFonts.pressStart2p(
                          color: Colors.white,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Radar Navigation Controls (Zoom & Recenter) ─────────────────
          Positioned(
            left: 14,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCtrlButton(
                  icon: Icons.add,
                  tooltip: 'Zoom In',
                  onTap: _zoomIn,
                ),
                const SizedBox(height: 8),
                _buildCtrlButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom Out',
                  onTap: _zoomOut,
                ),
                const SizedBox(height: 8),
                _buildCtrlButton(
                  icon: Icons.my_location,
                  tooltip: 'Recenter Radar',
                  onTap: _recenter,
                ),
              ],
            ),
          ),

          // ── Spider-Web Radar (Bottom Right Mini-Widget) ─────────────────
          Positioned(
            bottom: 14,
            right: 14,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xB3081428),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.neonBlue.withValues(alpha: 0.65),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonBlue.withValues(alpha: 0.25),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(4),
              child: const SpiderWebRadar(size: 100),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtrlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xDD071228),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.neonBlue.withValues(alpha: 0.4),
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.neonBlue, size: 20),
        ),
      ),
    );
  }

  Widget _buildCenterBeacon() {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: AppColors.neonBlue.withValues(alpha: 0.35),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.neonBlue,
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withValues(alpha: 0.6),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildSpotPin(SpotModel spot) {
    final isOwn = spot.userId == widget.myUid;
    final variantStyle = SpideyAvatarStyleExtension.fromSeed(
      '${spot.nickname}_${spot.userId}_${spot.id}',
    );

    // Calculate deterministic offset based on spot ID and coordinates
    final hash = (spot.id.hashCode & 0x7FFFFFFF) % 360;
    final angle = (hash * math.pi / 180.0);
    final distanceIndex = (spot.id.length * 47) % 280 + 70.0;

    final dx = distanceIndex * math.cos(angle);
    final dy = distanceIndex * math.sin(angle);

    return Transform.translate(
      offset: Offset(dx, dy),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => widget.onSpotTap(spot),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar Badge
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: isOwn
                          ? const Color(0xFFFFD700).withValues(alpha: 0.7)
                          : AppColors.neonBlue.withValues(alpha: 0.6),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: SpideyAvatarBadge(
                  style: variantStyle,
                  size: isOwn ? 48 : 42,
                  isOwn: isOwn,
                ),
              ),
              const SizedBox(height: 4),

              // Nameplate Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isOwn
                      ? const Color(0xEE8A1800)
                      : const Color(0xEE0A1832),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isOwn ? const Color(0xFFFFCC00) : AppColors.neonBlue,
                    width: 1.0,
                  ),
                ),
                child: Text(
                  spot.nickname.toUpperCase(),
                  style: GoogleFonts.pressStart2p(
                    color: Colors.white,
                    fontSize: 7.0,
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

class _WebRadarBackgroundPainter extends CustomPainter {
  const _WebRadarBackgroundPainter({required this.sweepAngle});

  final double sweepAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2 - 20;

    // 1. Grid background lines
    final gridPaint = Paint()
      ..color = const Color(0xFF0D2240).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const step = 45.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Concentric Radar Distance Rings
    final ringPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rings = [0.2, 0.4, 0.65, 0.85, 1.0];
    for (final rFactor in rings) {
      canvas.drawCircle(center, maxRadius * rFactor, ringPaint);
    }

    // 3. Radial Spoke Axes
    final spokePaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 8; i++) {
      final rad = i * math.pi / 4;
      final end = Offset(
        center.dx + maxRadius * math.cos(rad),
        center.dy + maxRadius * math.sin(rad),
      );
      canvas.drawLine(center, end, spokePaint);
    }

    // 4. Rotating Radar Sweep Beam (360 degree sweep)
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: math.pi / 2,
        colors: [
          AppColors.neonBlue.withValues(alpha: 0.35),
          AppColors.neonBlue.withValues(alpha: 0.0),
        ],
        transform: GradientRotation(sweepAngle - math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, maxRadius, sweepPaint);

    // Sweep edge line
    final sweepLinePaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.8)
      ..strokeWidth = 2.0;
    final sweepLineEnd = Offset(
      center.dx + maxRadius * math.cos(sweepAngle),
      center.dy + maxRadius * math.sin(sweepAngle),
    );
    canvas.drawLine(center, sweepLineEnd, sweepLinePaint);
  }

  @override
  bool shouldRepaint(covariant _WebRadarBackgroundPainter oldDelegate) {
    return oldDelegate.sweepAngle != sweepAngle;
  }
}
