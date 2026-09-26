import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

class LocationService {
  final _log = Logger();

  /// Request permissions and return current position.
  /// Rounds to ~1 km precision for privacy.
  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _log.w('Location services disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _log.w('Location permission denied');
          return null;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _log.e('Location permission permanently denied');
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );

      // Round to ~1 km for privacy
      return Position(
        latitude:  _roundTo1km(pos.latitude),
        longitude: _roundTo1km(pos.longitude),
        timestamp: pos.timestamp,
        accuracy: pos.accuracy,
        altitude: pos.altitude,
        altitudeAccuracy: pos.altitudeAccuracy,
        heading: pos.heading,
        headingAccuracy: pos.headingAccuracy,
        speed: pos.speed,
        speedAccuracy: pos.speedAccuracy,
      );
    } catch (e) {
      _log.e('Location fetch failed', error: e);
      return null;
    }
  }

  /// Round coordinate to ~1 km precision (2 decimal places ≈ 1.1 km).
  double _roundTo1km(double coord) =>
      (coord * 100).roundToDouble() / 100;
}
