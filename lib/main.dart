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
  await dotenv.load(fileName: '.env');

  // Set Mapbox access token
  if (AppEnv.mapboxPublicToken.isNotEmpty) {
    MapboxOptions.setAccessToken(AppEnv.mapboxPublicToken);
  }

  // Init Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
