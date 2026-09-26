import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed, null-safe access to every .env variable.
abstract class AppEnv {
  // ── Mapbox ────────────────────────────────────────────────
  static String get mapboxPublicToken =>
      dotenv.env['MAPBOX_PUBLIC_TOKEN'] ?? '';

  // ── Firebase (Auth + Firestore) ───────────────────────────
  static String get firebaseApiKey =>
      dotenv.env['FIREBASE_API_KEY'] ?? '';
  static String get firebaseAppId =>
      dotenv.env['FIREBASE_APP_ID'] ?? '';
  static String get firebaseMessagingSenderId =>
      dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';
  static String get firebaseProjectId =>
      dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  static String get firebaseStorageBucket =>
      dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';

  // ── Cloudinary (Image Uploads) ────────────────────────────
  static String get cloudinaryCloudName =>
      dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  static String get cloudinaryApiKey =>
      dotenv.env['CLOUDINARY_API_KEY'] ?? '';
  static String get cloudinaryApiSecret =>
      dotenv.env['CLOUDINARY_API_SECRET'] ?? '';
  static String get cloudinaryUploadPreset =>
      dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? 'spidey_tracker';

  /// Cloudinary upload endpoint (unsigned preset)
  static String get cloudinaryUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';
}
