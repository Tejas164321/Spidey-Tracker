import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/spot_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/cloudinary_service.dart';
import '../data/services/location_service.dart';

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

// ── Repository ────────────────────────────────────────────
final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => SpotRepository(ref.read(firestoreProvider)),
);

// ── Current user stream ───────────────────────────────────
final currentUserProvider = StreamProvider<User?>(
  (ref) => ref.read(authServiceProvider).authStateChanges,
);

// ── Active spots stream ───────────────────────────────────
final activeSpotsProvider = StreamProvider(
  (ref) => ref.read(spotRepositoryProvider).watchActiveSpots(),
);
