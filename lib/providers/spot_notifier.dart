import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/spot_model.dart';
import 'app_providers.dart';

// ── State ──────────────────────────────────────────────────
enum SpotStatus { idle, loading, success, error }

class SpotState {
  final SpotStatus status;
  final String? errorMessage;
  final SpotModel? myActiveSpot;
  final bool isGpsNeeded;

  const SpotState({
    this.status = SpotStatus.idle,
    this.errorMessage,
    this.myActiveSpot,
    this.isGpsNeeded = false,
  });

  SpotState copyWith({
    SpotStatus? status,
    String? errorMessage,
    SpotModel? myActiveSpot,
    bool clearSpot = false,
    bool? isGpsNeeded,
  }) {
    return SpotState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      myActiveSpot: clearSpot ? null : (myActiveSpot ?? this.myActiveSpot),
      isGpsNeeded: isGpsNeeded ?? this.isGpsNeeded,
    );
  }
}

// ── Notifier ───────────────────────────────────────────────
class SpotNotifier extends StateNotifier<SpotState> {
  SpotNotifier(this._ref) : super(const SpotState());

  final Ref _ref;

  /// Helper to get persistent device-specific unique identifier across all app reloads & restarts
  Future<String> _ensureUid() async {
    final profileService = _ref.read(spideyProfileServiceProvider);
    return await profileService.getOrCreateDeviceId();
  }

  /// Interactive flow when GPS warning button is tapped.
  /// Prompts permissions, enables GPS, locks user coordinates,
  /// drops/relocates the spot (valid 3H), and clears warning.
  Future<bool> activateGpsAndMarkSpot({
    required String nickname,
  }) async {
    state = state.copyWith(status: SpotStatus.loading);
    try {
      final uid = await _ensureUid();
      final locationSvc = _ref.read(locationServiceProvider);
      final pos = await locationSvc.requestAndEnableGps();

      if (pos == null) {
        state = state.copyWith(
          status: SpotStatus.error,
          isGpsNeeded: true,
          errorMessage: 'GPS SENSORS REQUIRED TO LOCK LOCATION & TRACK HEROES.',
        );
        return false;
      }

      final repo = _ref.read(spotRepositoryProvider);
      final profileService = _ref.read(spideyProfileServiceProvider);
      final savedSpotId = await profileService.getSavedSpotId();
      final now = DateTime.now();
      final expiresAt = now.add(kDefaultSpotLifetime);
      final cleanName = nickname.trim().isEmpty ? 'Peter Parker (Earth-616)' : nickname.trim();

      SpotModel? existing = state.myActiveSpot;
      existing ??= await repo.getActiveSpotForUser(uid);
      if (existing == null && savedSpotId != null) {
        existing = await repo.getSpotById(savedSpotId);
      }

      if (existing != null && existing.id.isNotEmpty) {
        // Relocate existing spot, refresh 3-hour timer, and save ID
        await repo.updateSpotLocation(
          spotId: existing.id,
          latitude: pos.latitude,
          longitude: pos.longitude,
          expiresAt: expiresAt,
        );
        await profileService.saveActiveSpotId(existing.id);
        await repo.deleteOlderSpotsForNickname(cleanName, keepSpotId: existing.id);

        final updated = existing.copyWith(
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          nickname: cleanName,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
          isGpsNeeded: false,
        );
      } else {
        // Clean any older spots for this user/alias and create single device spot
        await repo.deleteAllSpotsForUser(uid);
        await repo.deleteOlderSpotsForNickname(cleanName);

        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: cleanName,
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          city: '',
        );

        final spotId = await repo.createSpot(newSpot);
        await profileService.saveActiveSpotId(spotId);

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
          isGpsNeeded: false,
        );
      }
      return true;
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        isGpsNeeded: true,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Explicitly clears the GPS warning badge/modal
  void clearGpsNeeded() {
    state = state.copyWith(isGpsNeeded: false, status: SpotStatus.idle);
  }

  /// Called on app startup when GPS permission is granted/active.
  /// Automatically acquires current GPS coordinates, updates the device's spot on the map,
  /// and refreshes the 3-hour expiry. Guarantees strictly 1 unique pin per device.
  Future<void> autoMarkInitialLocationOnAppOpen({
    required String nickname,
  }) async {
    try {
      final uid = await _ensureUid();
      final locationSvc = _ref.read(locationServiceProvider);

      final isReady = await locationSvc.isGpsReady();
      if (!isReady) {
        state = state.copyWith(isGpsNeeded: true);
        return;
      }

      final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
      if (pos == null) {
        state = state.copyWith(isGpsNeeded: true);
        return;
      }

      final repo = _ref.read(spotRepositoryProvider);
      final profileService = _ref.read(spideyProfileServiceProvider);
      final savedSpotId = await profileService.getSavedSpotId();
      final cleanName = nickname.trim().isEmpty ? 'Peter Parker (Earth-616)' : nickname.trim();

      SpotModel? existing = state.myActiveSpot;
      existing ??= await repo.getActiveSpotForUser(uid);
      if (existing == null && savedSpotId != null) {
        existing = await repo.getSpotById(savedSpotId);
      }

      final now = DateTime.now();
      final expiresAt = now.add(kDefaultSpotLifetime); // Exactly 3 hours

      if (existing != null) {
        // Update existing spot's coordinates & refresh 3-hour countdown
        await repo.updateSpotLocation(
          spotId: existing.id,
          latitude: pos.latitude,
          longitude: pos.longitude,
          expiresAt: expiresAt,
        );
        await profileService.saveActiveSpotId(existing.id);
        await repo.deleteOlderSpotsForNickname(cleanName, keepSpotId: existing.id);

        final updated = existing.copyWith(
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          nickname: cleanName,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
          isGpsNeeded: false,
        );
      } else {
        // Create fresh 3-hour spot at user's current GPS location
        await repo.deleteAllSpotsForUser(uid);
        await repo.deleteOlderSpotsForNickname(cleanName);

        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: cleanName,
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          city: '',
        );

        final spotId = await repo.createSpot(newSpot);
        await profileService.saveActiveSpotId(spotId);

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
          isGpsNeeded: false,
        );
      }
    } catch (e) {
      // Non-blocking on initial boot
    }
  }

  /// Updates active spot to user's new location when they move and tap
  /// the action button from the app. Refreshes the 3-hour timer and preserves
  /// any attached snapshot image.
  Future<void> updateLocationOnMove({
    String nickname = 'Peter Parker (Earth-616)',
  }) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      final uid = await _ensureUid();

      // Acquire fresh high-accuracy GPS coordinates
      final locationSvc = _ref.read(locationServiceProvider);
      final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
      if (pos == null) {
        state = state.copyWith(
          status: SpotStatus.error,
          isGpsNeeded: true,
          errorMessage: 'Could not acquire accurate GPS coordinates. Tap activate to turn on GPS.',
        );
        return;
      }

      final repo = _ref.read(spotRepositoryProvider);
      final profileService = _ref.read(spideyProfileServiceProvider);
      final savedSpotId = await profileService.getSavedSpotId();
      final now = DateTime.now();
      final expiresAt = now.add(kDefaultSpotLifetime); // 3-hour vanish timer
      final cleanName = nickname.trim().isEmpty ? 'Peter Parker (Earth-616)' : nickname.trim();

      // Check current in-memory spot or fetch from Firestore
      SpotModel? active = state.myActiveSpot;
      active ??= await repo.getActiveSpotForUser(uid);
      if (active == null && savedSpotId != null) {
        active = await repo.getSpotById(savedSpotId);
      }

      if (active != null && active.id.isNotEmpty) {
        // Relocate existing spot, refresh 3-hour timer, preserve any image attached
        await repo.updateSpotLocation(
          spotId: active.id,
          latitude: pos.latitude,
          longitude: pos.longitude,
          expiresAt: expiresAt,
        );
        await profileService.saveActiveSpotId(active.id);
        await repo.deleteOlderSpotsForNickname(cleanName, keepSpotId: active.id);

        final updated = active.copyWith(
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          nickname: cleanName,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
          isGpsNeeded: false,
        );
      } else {
        // Create new active spot (cleaning older spots so strictly 1 pin per user)
        await repo.deleteAllSpotsForUser(uid);
        await repo.deleteOlderSpotsForNickname(cleanName);

        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: cleanName,
          latitude: pos.latitude,
          longitude: pos.longitude,
          createdAt: now,
          expiresAt: expiresAt,
          city: '',
        );

        final spotId = await repo.createSpot(newSpot);
        await profileService.saveActiveSpotId(spotId);

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
          isGpsNeeded: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Backward-compatible alias for updateLocationOnMove
  Future<void> shareSpidey({
    String nickname = 'Peter Parker (Earth-616)',
    bool replaceExisting = true,
  }) async {
    await updateLocationOnMove(nickname: nickname);
  }

  /// Backward-compatible alias for initial broadcast
  Future<void> autoBroadcastInitialLocation({required String nickname}) async {
    await autoMarkInitialLocationOnAppOpen(nickname: nickname);
  }

  /// Attach photo evidence to user's marked spot (lasts for the 3-hour duration)
  Future<bool> attachImageToSpot({
    required File imageFile,
    String? headline,
  }) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      final uid = await _ensureUid();
      final repo = _ref.read(spotRepositoryProvider);

      // Upload to Cloudinary
      final cloudinarySvc = _ref.read(cloudinaryServiceProvider);
      final imageUrl = await cloudinarySvc.uploadSpotImage(imageFile, uid);

      var active = state.myActiveSpot;
      active ??= await repo.getActiveSpotForUser(uid);

      if (active != null && active.id.isNotEmpty) {
        await repo.updateSpotImage(
          active.id,
          imageUrl,
          headline: headline,
        );

        final updated = active.copyWith(
          imageUrl: imageUrl,
          city: headline ?? active.city,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
        );
        return true;
      } else {
        // If no spot exists, create one at current GPS coordinates with this image
        final locationSvc = _ref.read(locationServiceProvider);
        final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
        if (pos == null) {
          state = state.copyWith(
            status: SpotStatus.error,
            errorMessage: 'GPS lock required to attach evidence to map.',
          );
          return false;
        }

        final now = DateTime.now();
        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: 'Peter Parker (Daily Bugle)',
          latitude: pos.latitude,
          longitude: pos.longitude,
          imageUrl: imageUrl,
          createdAt: now,
          expiresAt: now.add(kDefaultSpotLifetime),
          city: headline ?? 'DAILY BUGLE EXCLUSIVE SCOOP',
        );

        await repo.deleteAllSpotsForUser(uid);
        final spotId = await repo.createSpot(newSpot);
        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
        );
        return true;
      }
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Attach a random Spider-Man Multiverse photo directly to the user's marked spot
  Future<bool> attachMultiversePhoto({
    required String imageUrl,
    String? headline,
  }) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      final uid = await _ensureUid();
      final repo = _ref.read(spotRepositoryProvider);

      var active = state.myActiveSpot;
      active ??= await repo.getActiveSpotForUser(uid);

      if (active != null && active.id.isNotEmpty) {
        await repo.updateSpotImage(
          active.id,
          imageUrl,
          headline: headline,
        );

        final updated = active.copyWith(
          imageUrl: imageUrl,
          city: headline ?? active.city,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
        );
        return true;
      } else {
        // Create spot at current location with this multiverse image
        final locationSvc = _ref.read(locationServiceProvider);
        final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
        if (pos == null) {
          state = state.copyWith(
            status: SpotStatus.error,
            errorMessage: 'GPS lock required to attach evidence to map.',
          );
          return false;
        }

        final now = DateTime.now();
        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: 'Peter Parker (Multiverse)',
          latitude: pos.latitude,
          longitude: pos.longitude,
          imageUrl: imageUrl,
          createdAt: now,
          expiresAt: now.add(kDefaultSpotLifetime),
          city: headline ?? 'MULTIVERSE SIGHTING CONFIRMED',
        );

        await repo.deleteAllSpotsForUser(uid);
        final spotId = await repo.createSpot(newSpot);
        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
        );
        return true;
      }
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Captures a live Daily Bugle scoop snapshot.
  /// Attaches directly to the user's active spot (retaining its remaining time until the 3-hour mark vanishes),
  /// or creates a fresh spot at the current GPS location lasting the standard 3 hours.
  Future<bool> publishBugleSnapshot({
    required File imageFile,
    required String headline,
    String nickname = 'Peter Parker (Daily Bugle)',
  }) async {
    state = state.copyWith(status: SpotStatus.loading);

    try {
      final uid = await _ensureUid();
      final repo = _ref.read(spotRepositoryProvider);

      // 1. Upload photo to Cloudinary
      final cloudinarySvc = _ref.read(cloudinaryServiceProvider);
      String? imageUrl;
      try {
        imageUrl = await cloudinarySvc.uploadSpotImage(imageFile, uid);
      } catch (uploadErr) {
        // Continue or rethrow
      }

      if (imageUrl == null || imageUrl.isEmpty) {
        state = state.copyWith(
          status: SpotStatus.error,
          errorMessage: 'Image upload failed. Check connection.',
        );
        return false;
      }

      final cleanHeadline = headline.trim().isEmpty
          ? 'DAILY BUGLE EXCLUSIVE SCOOP'
          : headline.trim();

      // 2. Check if user already has an active spot to attach evidence to
      var active = state.myActiveSpot;
      active ??= await repo.getActiveSpotForUser(uid);

      if (active != null && active.id.isNotEmpty) {
        // Keep existing coordinates and remaining expiry time!
        await repo.updateSpotImage(
          active.id,
          imageUrl,
          headline: cleanHeadline,
        );

        final updated = active.copyWith(
          imageUrl: imageUrl,
          city: cleanHeadline,
        );

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: updated,
        );
        return true;
      } else {
        // No spot yet: acquire GPS and create fresh 3-hour spot
        final locationSvc = _ref.read(locationServiceProvider);
        final pos = await locationSvc.getCurrentLocation(highAccuracy: true);
        if (pos == null) {
          state = state.copyWith(
            status: SpotStatus.error,
            errorMessage: 'Could not acquire accurate GPS coordinates.',
          );
          return false;
        }

        final now = DateTime.now();
        final expiresAt = now.add(kDefaultSpotLifetime); // Standard 3-hour lifetime

        final newSpot = SpotModel(
          id: '',
          userId: uid,
          nickname: nickname.trim().isEmpty
              ? 'Peter Parker (Daily Bugle)'
              : nickname.trim(),
          latitude: pos.latitude,
          longitude: pos.longitude,
          imageUrl: imageUrl,
          createdAt: now,
          expiresAt: expiresAt,
          city: cleanHeadline,
        );

        await repo.deleteAllSpotsForUser(uid);
        final spotId = await repo.createSpot(newSpot);

        state = state.copyWith(
          status: SpotStatus.success,
          myActiveSpot: newSpot.copyWith(id: spotId),
        );
        return true;
      }
    } catch (e) {
      state = state.copyWith(
        status: SpotStatus.error,
        errorMessage: e.toString(),
      );
      return false;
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
