import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/spot_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/spot_notifier.dart';
import '../widgets/spider_web_radar.dart';
import '../widgets/spot_detail_sheet.dart';

/// Mapbox map widget with custom dark-navy style and Spidey spot markers.
class SpideyMapView extends ConsumerStatefulWidget {
  const SpideyMapView({super.key});

  @override
  ConsumerState<SpideyMapView> createState() => _SpideyMapViewState();
}

class _SpideyMapViewState extends ConsumerState<SpideyMapView> {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _annotationManager;
  final Map<String, PointAnnotation> _annotations = {};

  static const _initialCenter = Point(coordinates: Position(20.0, 20.0));
  static const _initialZoom = 2.2;

  @override
  Widget build(BuildContext context) {
    final spotsAsync = ref.watch(activeSpotsProvider);
    final mySpot = ref.watch(spotNotifierProvider).myActiveSpot;
    final myUid = ref.watch(authServiceProvider).uid;

    // Update markers when spots change
    spotsAsync.whenData((spots) {
      _syncMarkers(spots, myUid);
    });

    return Stack(
      children: [
        // ── Mapbox Map ──────────────────────────────────
        MapWidget(
          key: const ValueKey('spideyMap'),
          styleUri: MapboxStyles.DARK,
          cameraOptions: CameraOptions(
            center: _initialCenter,
            zoom: _initialZoom,
          ),
          onMapCreated: _onMapCreated,
        ),
        // ── Spider-Web Radar (bottom-right) ─────────────
        Positioned(
          bottom: 16,
          right: 12,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.darkNavy.withOpacity(0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.neonBlue.withOpacity(0.5),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(4),
            child: const SpiderWebRadar(size: 110),
          ),
        ),
        // ── Ruler ticks (left side) ─────────────────────
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: _VerticalRuler(),
        ),
      ],
    );
  }

  Future<void> _onMapCreated(MapboxMap map) async {
    _mapboxMap = map;

    // Apply dark navy style customisation
    await map.style.setStyleImportConfigProperty(
      'basemap', 'lightPreset', 'night',
    );

    // Disable compass & attribution overlays for clean look
    await map.compass.updateSettings(CompassSettings(enabled: false));
    await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));

    // Create annotation manager for spot markers
    _annotationManager = await map.annotations
        .createPointAnnotationManager();

    _annotationManager!.addOnPointAnnotationClickListener(
      _SpotAnnotationClickListener(
        onTap: (annotationId) => _onMarkerTap(annotationId),
      ),
    );
  }

  Future<void> _syncMarkers(List<SpotModel> spots, String? myUid) async {
    if (_annotationManager == null) return;

    final currentIds = spots.map((s) => s.id).toSet();
    final existingIds = _annotations.keys.toSet();

    // Remove stale markers
    final toRemove = existingIds.difference(currentIds);
    for (final id in toRemove) {
      final ann = _annotations[id];
      if (ann != null) {
        await _annotationManager!.delete(ann);
        _annotations.remove(id);
      }
    }

    // Add new markers
    final toAdd = spots.where((s) => !existingIds.contains(s.id));
    for (final spot in toAdd) {
      final isOwn = spot.userId == myUid;
      final bytes = await _buildMarkerImage(isOwn);
      final ann = await _annotationManager!.create(
        PointAnnotationOptions(
          geometry: Point(
            coordinates: Position(spot.longitude, spot.latitude),
          ),
          image: bytes,
          imageHeightInPx: 60,
          imageWidthInPx: 60,
          textField: spot.nickname,
          textSize: 8,
          textColor: AppColors.textWhite.value,
          textOffset: [0, 1.5],
        ),
      );
      _annotations[spot.id] = ann;
    }
  }

  Future<Uint8List> _buildMarkerImage(bool isOwn) async {
    // Load from assets
    final assetPath = isOwn
        ? 'assets/images/star_marker.png'
        : 'assets/images/spider_marker.png';
    final byteData = await rootBundle.load(assetPath);
    return byteData.buffer.asUint8List();
  }

  void _onMarkerTap(String annotationId) {
    // Find spot by matching annotation
    final spotsAsync = ref.read(activeSpotsProvider);
    spotsAsync.whenData((spots) {
      final entry = _annotations.entries
          .where((e) => e.value.id == annotationId)
          .firstOrNull;
      if (entry == null) return;

      final spot = spots.where((s) => s.id == entry.key).firstOrNull;
      if (spot == null) return;

      final myUid = ref.read(authServiceProvider).uid;
      SpotDetailSheet.show(
        context,
        spot,
        spot.userId == myUid,
        onDelete: () =>
            ref.read(spotNotifierProvider.notifier).deleteMySpot(),
      );
    });
  }
}

// ── Annotation click listener ─────────────────────────────
class _SpotAnnotationClickListener
    extends OnPointAnnotationClickListener {
  _SpotAnnotationClickListener({required this.onTap});
  final void Function(String) onTap;

  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    onTap(annotation.id);
    return true;
  }
}

// ── Vertical ruler widget ─────────────────────────────────
class _VerticalRuler extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      child: CustomPaint(
        painter: _VerticalRulerPainter(),
      ),
    );
  }
}

class _VerticalRulerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.neonBlue.withOpacity(0.5)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 8) {
      final isMajor = (y / 8).round() % 4 == 0;
      final tickW = isMajor ? 10.0 : 5.0;
      canvas.drawLine(
        Offset(size.width - tickW, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
