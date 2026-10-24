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
}
