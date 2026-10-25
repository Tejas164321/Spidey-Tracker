import 'package:shared_preferences/shared_preferences.dart';

class SpideyProfileService {
  static const String _keyName = 'spidey_multiverse_alias';

  static const List<String> popularVariants = [
    'Peter Parker (Earth-616)',
    'Miles Morales (Earth-1610)',
    'Gwen Stacy (Earth-65)',
    'Miguel O\'Hara (Earth-928)',
    'Spider-Punk (Earth-138)',
    'Spider-Noir (Earth-90214)',
    'Pavitr Prabhakar (Earth-50101)',
    'Ben Reilly (Scarlet Spider)',
    'Spider-Ham (Earth-8311)',
  ];

  static const String _keyDeviceId = 'spidey_persistent_device_id';
  static const String _keyActiveSpotId = 'spidey_active_spot_id';

  Future<String?> getSpideyName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName);
  }

  Future<void> saveSpideyName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name.trim());
  }

  Future<bool> hasSpideyName() async {
    final name = await getSpideyName();
    return name != null && name.trim().isNotEmpty;
  }

  /// Returns a persistent, unique device identifier stored in local preferences.
  /// Guarantees that across hard reloads, refreshes, and app restarts, the device
  /// retains the EXACT same user/device identity so spots are updated, not duplicated.
  Future<String> getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_keyDeviceId);
    if (id == null || id.isEmpty) {
      final rand = DateTime.now().microsecondsSinceEpoch.toString();
      id = 'spidey_device_$rand';
      await prefs.setString(_keyDeviceId, id);
    }
    return id;
  }

  Future<String?> getSavedSpotId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveSpotId);
  }

  Future<void> saveActiveSpotId(String spotId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActiveSpotId, spotId);
  }

  Future<void> clearSavedSpotId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyActiveSpotId);
  }
}
