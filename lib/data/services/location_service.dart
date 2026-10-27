import 'package:flutter/foundation.dart' show kIsWeb;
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

  /// Stream of location service enabled/disabled events (unsupported on Web)
  Stream<ServiceStatus> get serviceStatusStream {
    if (kIsWeb) {
      return const Stream<ServiceStatus>.empty();
    }
    try {
      return Geolocator.getServiceStatusStream();
    } catch (_) {
      return const Stream<ServiceStatus>.empty();
    }
  }

  /// Quick check if GPS service is enabled and permission is granted.
  Future<bool> isGpsReady() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  /// Interactive flow: prompts user to enable GPS and grant permission,
  /// then immediately acquires the current high-accuracy position.
  Future<Position?> requestAndEnableGps() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        // Give time for user to toggle and poll up to 8 seconds
        for (int i = 0; i < 16; i++) {
          await Future.delayed(const Duration(milliseconds: 500));
          serviceEnabled = await Geolocator.isLocationServiceEnabled();
          if (serviceEnabled) break;
        }
        if (!serviceEnabled) return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        return null;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        );
      }
      return null;
    } catch (e) {
      _log.e('requestAndEnableGps failed', error: e);
      return null;
    }
  }
}

