import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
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
  final _picker = ImagePicker();

  /// Drop or update a Spidey Beacon accurately on the grid.
  /// If [replaceExisting] is true, deletes any existing active spot first.
  Future<void> shareSpidey({
    String nickname = 'Peter Parker (Earth-616)',
    bool replaceExisting = true,
  }) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      // 1. Auth (anonymously)
      final auth = _ref.read(authServiceProvider);
      var user = auth.currentUser;
      user ??= await auth.signInAnonymously();
      final uid = user?.uid ?? 'anon_${DateTime.now().millisecondsSinceEpoch}';

      // 2. Check and clear existing spots for this user if replacing
      final repo = _ref.read(spotRepositoryProvider);
      if (replaceExisting) {
        await repo.deleteAllSpotsForUser(uid);
      }

      // 3. Fetch fresh high-accuracy GPS coordinates
      final locationSvc = _ref.read(locationServiceProvider);
      final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
      if (pos == null) {
        state = state.copyWith(
          status: SpotStatus.error,
          errorMessage: 'Could not acquire accurate GPS location.',
        );
        return;
      }

      // 4. Build fresh spot
      final now = DateTime.now();
      var spot = SpotModel(
        id: '',
        userId: uid,
        nickname: nickname.trim().isEmpty ? 'Peter Parker (Earth-616)' : nickname.trim(),
        latitude: pos.latitude,
        longitude: pos.longitude,
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 4)),
        city: '',
      );

      // 5. Create in Firestore
      final spotId = await repo.createSpot(spot);
      spot = spot.copyWith(imageUrl: null);

      // 6. Upload image via Cloudinary if any
      if (state.pendingImage != null) {
        final cloudinarySvc = _ref.read(cloudinaryServiceProvider);
        final url = await cloudinarySvc.uploadSpotImage(
          state.pendingImage!,
          uid,
        );
        await repo.updateSpotImage(spotId, url);
        spot = spot.copyWith(imageUrl: url);
      }

      state = state.copyWith(
        status: SpotStatus.success,
        myActiveSpot: SpotModel(
          id: spotId,
          userId: spot.userId,
          nickname: spot.nickname,
          latitude: spot.latitude,
          longitude: spot.longitude,
          imageUrl: spot.imageUrl,
          createdAt: spot.createdAt,
          expiresAt: spot.expiresAt,
          city: spot.city,
        ),
        clearImage: true,
      );
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Broadcast initial location on app start if no spot currently active
  Future<void> autoBroadcastInitialLocation({required String nickname}) async {
    try {
      final auth = _ref.read(authServiceProvider);
      final uid = auth.uid;
      if (uid != null) {
        final repo = _ref.read(spotRepositoryProvider);
        final existing = await repo.getActiveSpotForUser(uid);
        if (existing != null) {
          state = state.copyWith(myActiveSpot: existing);
          return;
        }
      }
      await shareSpidey(nickname: nickname, replaceExisting: true);
    } catch (_) {}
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
