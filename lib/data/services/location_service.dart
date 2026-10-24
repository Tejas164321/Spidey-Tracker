import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

class LocationService {
  final _log = Logger();

  /// Request permissions and return current accurate position.
  Future<Position?> getCurrentLocation({bool highAccuracy = true}) async {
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
        desiredAccuracy: highAccuracy ? LocationAccuracy.high : LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );

      return pos;
    } catch (e) {
      _log.e('Location fetch failed', error: e);
      return null;
    }
  }
}
