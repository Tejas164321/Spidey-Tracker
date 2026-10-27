import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import '../../core/constants/app_colors.dart';
import '../../data/models/spot_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/spot_notifier.dart';
import '../widgets/spidey_avatar_badge.dart';
import '../widgets/spider_web_radar.dart';
import '../widgets/spot_detail_sheet.dart';
import 'web_spidey_map_view.dart';

/// Mapbox map widget with custom dark-navy style, Spidey spot markers,
/// clean HUD without badges, and interactive spider-web radar.
class SpideyMapView extends ConsumerStatefulWidget {
  const SpideyMapView({super.key});

  @override
  ConsumerState<SpideyMapView> createState() => _SpideyMapViewState();
}

class _SpideyMapViewState extends ConsumerState<SpideyMapView> {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _annotationManager;
  final Map<String, PointAnnotation> _annotations = {};

  final _initialCenter = Point(coordinates: Position(20.0, 20.0));
  static const _initialZoom = 2.2;

  @override
  Widget build(BuildContext context) {
    final spotsAsync = ref.watch(activeSpotsProvider);
    final myUid = ref.watch(authServiceProvider).uid;

    if (kIsWeb) {
      final spots = spotsAsync.valueOrNull ?? [];
      return WebSpideyMapView(
        spots: spots,
        myUid: myUid,
        onSpotTap: (spot) {
          SpotDetailSheet.show(
            context,
            spot,
            spot.userId == myUid,
            onDelete: () =>
                ref.read(spotNotifierProvider.notifier).deleteMySpot(),
          );
        },
      );
    }

    // Smoothly fly camera to user's updated spot when deployed or updated
    ref.listen(spotNotifierProvider, (prev, next) {
      final mySpot = next.myActiveSpot;
      if (mySpot != null &&
          (prev?.myActiveSpot?.id != mySpot.id ||
           prev?.myActiveSpot?.latitude != mySpot.latitude ||
           prev?.myActiveSpot?.longitude != mySpot.longitude) &&
          _mapboxMap != null) {
        try {
          _mapboxMap?.flyTo(
            CameraOptions(
              center: Point(
                coordinates: Position(mySpot.longitude, mySpot.latitude),
              ),
              zoom: 13.0,
            ),
            MapAnimationOptions(duration: 1200),
          );
        } catch (_) {}
      }
    });

    // Spidey Sense trigger: focus camera on current location at optimal neighborhood range
    ref.listen(spideySenseTriggerProvider, (prev, next) async {
      if (next > 0 && _mapboxMap != null) {
        double? targetLat;
        double? targetLng;

        final mySpot = ref.read(spotNotifierProvider).myActiveSpot;
        if (mySpot != null) {
          targetLat = mySpot.latitude;
          targetLng = mySpot.longitude;
        } else {
          try {
            final pos =
                await ref.read(locationServiceProvider).getCurrentLocation();
            if (pos != null) {
              targetLat = pos.latitude;
              targetLng = pos.longitude;
            }
          } catch (e) {
            debugPrint('Spidey Sense GPS acquisition: $e');
          }
        }

        if (targetLat != null && targetLng != null && _mapboxMap != null) {
          try {
            await _mapboxMap?.flyTo(
              CameraOptions(
                center: Point(
                  coordinates: Position(targetLng, targetLat),
                ),
                zoom: 12.8, // Optimal focus range to locate nearby Spideys
              ),
              MapAnimationOptions(duration: 1100),
            );
          } catch (_) {}
        }
      }
    });

    // Update markers when spots change
    spotsAsync.whenData((spots) {
      _syncMarkers(spots, myUid);
    });

    return Stack(
      children: [
        // ── 1. Mapbox Map (fully expanded & symmetrical edge-to-edge) ──
        Positioned.fill(
          child: MapWidget(
            key: const ValueKey('spideyMap'),
            styleUri: MapboxStyles.DARK,
            cameraOptions: CameraOptions(
              center: _initialCenter,
              zoom: _initialZoom,
            ),
            onMapCreated: _onMapCreated,
          ),
        ),

        // ── 2. Spider-Web Radar (bottom-right) ──────────────────────
        Positioned(
          bottom: 14,
          right: 14,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xB3081428), // 70% glassmorphic deep navy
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
                const BoxShadow(
                  color: Colors.black45,
                  offset: Offset(1, 3),
                  blurRadius: 4,
                ),
              ],
            ),
            padding: const EdgeInsets.all(4),
            child: const SpiderWebRadar(size: 105),
          ),
        ),
      ],
    );
  }

  Future<void> _onMapCreated(MapboxMap map) async {
    _mapboxMap = map;

    // Apply dark navy night style customisation safely
    try {
      await map.style.setStyleImportConfigProperty(
        'basemap',
        'lightPreset',
        'night',
      );
    } catch (_) {}

    // Clean HUD: disable compass
    try {
      await map.compass.updateSettings(CompassSettings(enabled: false));
    } catch (_) {}

    // Clean HUD: disable Mapbox logo watermark and attribution badge
    try {
      await map.logo.updateSettings(LogoSettings(enabled: false));
    } catch (_) {}
    try {
      await map.attribution.updateSettings(AttributionSettings(enabled: false));
    } catch (_) {}

    // NOTE: Avoid map.scaleBar.updateSettings to prevent Android Pigeon
    // RangeError (index 17) due to Maps SDK field mismatch.

    // Create annotation manager for spot markers safely
    try {
      _annotationManager =
          await map.annotations.createPointAnnotationManager();

      _annotationManager!.tapEvents(
        onTap: (annotation) => _onMarkerTap(annotation.id),
      );

      // Immediately sync any existing spots that were fetched while map was initializing
      final spots = ref.read(activeSpotsProvider).valueOrNull ?? [];
      if (spots.isNotEmpty) {
        _syncMarkers(spots, ref.read(authServiceProvider).uid);
      }
    } catch (e) {
      debugPrint('Error initializing PointAnnotationManager: $e');
    }

    // Immediately focus camera on active spot or current GPS location
    try {
      final activeSpot = ref.read(spotNotifierProvider).myActiveSpot;
      if (activeSpot != null) {
        await map.setCamera(
          CameraOptions(
            center: Point(
              coordinates: Position(activeSpot.longitude, activeSpot.latitude),
            ),
            zoom: 13.0,
          ),
        );
      } else {
        final pos = await ref.read(locationServiceProvider).getCurrentLocation();
        if (pos != null && mounted) {
          await map.flyTo(
            CameraOptions(
              center: Point(
                coordinates: Position(pos.longitude, pos.latitude),
              ),
              zoom: 13.0,
            ),
            MapAnimationOptions(duration: 800),
          );
        }
      }
    } catch (e) {
      debugPrint('Initial camera focus error: $e');
    }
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
        try {
          await _annotationManager!.delete(ann);
        } catch (_) {}
        _annotations.remove(id);
      }
    }

    // Add new markers with custom 2D comic Spider-Man components & nameplates
    final toAdd = spots.where((s) => !existingIds.contains(s.id));
    for (final spot in toAdd) {
      try {
        final isOwn = spot.userId == myUid;
        // Deterministically derive a distinct multiverse Spidey variant from seed
        final variantStyle = SpideyAvatarStyleExtension.fromSeed(
          '${spot.nickname}_${spot.userId}_${spot.id}',
        );

        // Generate crisp 2D comic marker PNG with custom avatar and comic nameplate
        final markerBytes = await SpideyMarkerGenerator.generateMarkerBytes(
          nickname: spot.nickname,
          style: variantStyle,
          isOwn: isOwn,
        );

        final ann = await _annotationManager!.create(
          PointAnnotationOptions(
            geometry: Point(
              coordinates: Position(spot.longitude, spot.latitude),
            ),
            image: markerBytes,
            iconSize: isOwn ? 1.05 : 0.95,
            iconAnchor: IconAnchor.BOTTOM,
          ),
        );
        _annotations[spot.id] = ann;
      } catch (e) {
        debugPrint('Safe marker creation caught: $e');
      }
    }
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
