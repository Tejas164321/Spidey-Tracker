import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_env.dart';
import 'firebase_options.dart';
import 'ui/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('dotenv error: $e');
  }

  // Set Mapbox access token (native Android/iOS only, not supported on web)
  if (!kIsWeb && AppEnv.mapboxPublicToken.isNotEmpty) {
    try {
      MapboxOptions.setAccessToken(AppEnv.mapboxPublicToken);
    } catch (e) {
      debugPrint('MapboxOptions error: $e');
    }
  }

  // Init Firebase safely
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase.initializeApp warning: $e');
  }

  runApp(const ProviderScope(child: SpideyTrackerApp()));
}

class SpideyTrackerApp extends StatelessWidget {
  const SpideyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spidey Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.neonBlue,
          secondary: AppColors.spiderRed,
          surface: AppColors.darkNavy,
        ),
        scaffoldBackgroundColor: AppColors.darkNavy,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
