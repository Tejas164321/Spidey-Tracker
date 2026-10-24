import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/spot_model.dart';
import '../data/repositories/spot_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/cloudinary_service.dart';
import '../data/services/location_service.dart';
import '../data/services/spidey_profile_service.dart';

// ── Firebase singletons ───────────────────────────────────
final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);

// ── Services ──────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(firebaseAuthProvider)),
);
final locationServiceProvider = Provider<LocationService>(
  (_) => LocationService(),
);
final cloudinaryServiceProvider = Provider<CloudinaryService>(
  (_) => CloudinaryService(),
);
final spideyProfileServiceProvider = Provider<SpideyProfileService>(
  (_) => SpideyProfileService(),
);
final userSpideyNameProvider = StateProvider<String>((ref) => '');
final spideySenseTriggerProvider = StateProvider<int>((ref) => 0);

// ── Repository ────────────────────────────────────────────
final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => SpotRepository(ref.read(firestoreProvider)),
);

// ── Auto-purge ticker: ticks every 30s to guarantee spots vanish on the 3-hour mark ──
final autoVanishTickerProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now());
});

// ── Raw Firestore active spots stream (Global) ───────────
final _rawActiveSpotsProvider = StreamProvider<List<SpotModel>>((ref) {
  // Watches all active spots globally across the multiverse.
  // In future revisions, radiusKm with user location can be passed to limit clutter.
  return ref.watch(spotRepositoryProvider).watchActiveSpots();
});

// ── Active spots provider (Global, auto-purges spots at the exact 3-hour mark) ──
final activeSpotsProvider = Provider<AsyncValue<List<SpotModel>>>((ref) {
  final rawAsync = ref.watch(_rawActiveSpotsProvider);
  ref.watch(autoVanishTickerProvider); // Re-evaluates on every 30-second tick

  return rawAsync.whenData((spots) {
    final now = DateTime.now();
    return spots.where((s) => s.expiresAt.isAfter(now)).toList();
  });
});
