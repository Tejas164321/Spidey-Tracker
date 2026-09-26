import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../data/models/spot_model.dart';
import 'app_providers.dart';

// ── State ──────────────────────────────────────────────────
enum SpotStatus { idle, loading, success, error }

class SpotState {
  final SpotStatus status;
  final String? errorMessage;
  final SpotModel? myActiveSpot;
  final File? pendingImage;

  const SpotState({
    this.status = SpotStatus.idle,
    this.errorMessage,
    this.myActiveSpot,
    this.pendingImage,
  });

  SpotState copyWith({
    SpotStatus? status,
    String? errorMessage,
    SpotModel? myActiveSpot,
    File? pendingImage,
    bool clearImage = false,
    bool clearSpot = false,
  }) {
    return SpotState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      myActiveSpot: clearSpot ? null : (myActiveSpot ?? this.myActiveSpot),
      pendingImage: clearImage ? null : (pendingImage ?? this.pendingImage),
    );
  }
}

// ── Notifier ───────────────────────────────────────────────
class SpotNotifier extends StateNotifier<SpotState> {
  SpotNotifier(this._ref) : super(const SpotState());

  final Ref _ref;
  final _uuid = const Uuid();
  final _picker = ImagePicker();

  Future<void> shareSpidey({String nickname = 'SpideyFan'}) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      // 1. Auth
      final auth = _ref.read(authServiceProvider);
      final user = await auth.signInAnonymously();
      if (user == null) throw Exception('Auth failed');

      // 2. Check existing active spot
      final repo = _ref.read(spotRepositoryProvider);
      final existing = await repo.getActiveSpotForUser(user.uid);
      if (existing != null) {
        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: existing,
        );
        return;
      }

      // 3. Location
      final locationSvc = _ref.read(locationServiceProvider);
      final pos = await locationSvc.getCurrentLocation();
      if (pos == null) {
        state = state.copyWith(
          status: SpotStatus.error,
          errorMessage: 'Could not get location',
        );
        return;
      }

      // 4. Build spot
      final now = DateTime.now();
      var spot = SpotModel(
        id:        '',
        userId:    user.uid,
        nickname:  '$nickname${user.uid.substring(0, 4).toUpperCase()}',
        latitude:  pos.latitude,
        longitude: pos.longitude,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 4)),
        city:      '',
      );

      // 5. Create in Firestore
      final spotId = await repo.createSpot(spot);

      // 6. Upload image via Cloudinary if any
      if (state.pendingImage != null) {
        final cloudinarySvc = _ref.read(cloudinaryServiceProvider);
        final url = await cloudinarySvc.uploadSpotImage(
          state.pendingImage!,
          user.uid,
        );
        await repo.updateSpotImage(spotId, url);
        spot = spot.copyWith(imageUrl: url);
      }

      state = state.copyWith(
        status: SpotStatus.success,
        myActiveSpot: spot,
        clearImage: true,
      );
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> pickImage() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 800,
    );
    if (xFile != null) {
      state = state.copyWith(pendingImage: File(xFile.path));
    }
  }

  Future<void> deleteMySpot() async {
    final spotId = state.myActiveSpot?.id;
    if (spotId == null || spotId.isEmpty) return;
    await _ref.read(spotRepositoryProvider).deleteSpot(spotId);
    state = state.copyWith(status: SpotStatus.idle, clearSpot: true);
  }

  void reset() => state = const SpotState();
}

final spotNotifierProvider =
    StateNotifierProvider<SpotNotifier, SpotState>(
  (ref) => SpotNotifier(ref),
);
