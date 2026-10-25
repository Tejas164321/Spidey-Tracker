import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import '../models/spot_model.dart';

class SpotRepository {
  SpotRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final _log = Logger();

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('spots');

  // ── Stream of active (non-expired) spots ──────────────────
  /// Currently GLOBAL across the multiverse. All active spots worldwide are streamed.
  /// In the future, pass [radiusKm] with [userLat] and [userLng] to limit spots to a local
  /// radius and prevent clutter on mobile screens.
  Stream<List<SpotModel>> watchActiveSpots({
    double? radiusKm,
    double? userLat,
    double? userLng,
  }) {
    final now = Timestamp.fromDate(DateTime.now());
    return _collection
        .where('expiresAt', isGreaterThan: now)
        .orderBy('expiresAt', descending: false)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map(SpotModel.fromFirestore)
              .where((s) => !s.isExpired)
              .toList();

          // Strictly enforce: ONE PIN PER USER / DEVICE AT ALL TIMES
          // If duplicate pins exist (e.g. from previous reloads before persistent device IDs),
          // keep strictly the freshest newest spot for each hero/device!
          final Map<String, SpotModel> activeHeroes = {};
          for (final spot in list) {
            final primaryKey = spot.userId;
            final aliasKey = spot.nickname.trim();
            final existingByUid = activeHeroes[primaryKey];
            final existingByAlias = aliasKey.isNotEmpty ? activeHeroes[aliasKey] : null;

            final existing = existingByUid ?? existingByAlias;
            if (existing == null || spot.createdAt.isAfter(existing.createdAt)) {
              if (existing != null) {
                activeHeroes.remove(existing.userId);
                activeHeroes.remove(existing.nickname.trim());
              }
              activeHeroes[primaryKey] = spot;
              if (aliasKey.isNotEmpty) {
                activeHeroes[aliasKey] = spot;
              }
            }
          }
          final uniqueList = activeHeroes.values.toSet().toList();

          // Future radius filter hook (currently global if radiusKm is null)
          if (radiusKm != null && userLat != null && userLng != null) {
            return uniqueList.where((spot) {
              final distanceMeters = Geolocator.distanceBetween(
                userLat,
                userLng,
                spot.latitude,
                spot.longitude,
              );
              return distanceMeters <= (radiusKm * 1000);
            }).toList();
          }

          return uniqueList;
        })
        .handleError((e) {
          _log.w('watchActiveSpots stream error: $e');
          return <SpotModel>[];
        });
  }

  // ── Single spot by ID ─────────────────────────────────────
  Future<SpotModel?> getSpot(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return SpotModel.fromFirestore(doc);
  }

  // ── Create a new spot ─────────────────────────────────────
  Future<String> createSpot(SpotModel spot) async {
    try {
      final ref = await _collection.add(spot.toFirestore());
      _log.i('Spot created: ${ref.id}');
      return ref.id;
    } catch (e) {
      _log.e('createSpot failed', error: e);
      rethrow;
    }
  }

  // ── Update existing spot coordinates & refresh 3-hour expiry ──
  Future<void> updateSpotLocation({
    required String spotId,
    required double latitude,
    required double longitude,
    required DateTime expiresAt,
  }) async {
    try {
      await _collection.doc(spotId).update({
        'latitude': latitude,
        'longitude': longitude,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      _log.i('Spot location updated: $spotId');
    } catch (e) {
      _log.e('updateSpotLocation failed', error: e);
      rethrow;
    }
  }

  // ── Update image URL and optional headline after upload ───
  Future<void> updateSpotImage(
    String spotId,
    String imageUrl, {
    String? headline,
  }) async {
    final data = <String, dynamic>{'imageUrl': imageUrl};
    if (headline != null && headline.trim().isNotEmpty) {
      data['city'] = headline.trim();
    }
    await _collection.doc(spotId).update(data);
    _log.i('Spot image updated: $spotId');
  }

  // ── Full merge update of a spot ───────────────────────────
  Future<void> updateSpot(SpotModel spot) async {
    await _collection
        .doc(spot.id)
        .set(spot.toFirestore(), SetOptions(merge: true));
    _log.i('Spot updated in full: ${spot.id}');
  }

  // ── Delete own spot ───────────────────────────────────────
  Future<void> deleteSpot(String spotId) async {
    await _collection.doc(spotId).delete();
    _log.i('Spot deleted: $spotId');
  }

  // ── Check if user already has active spot (no composite index needed) ──
  Future<SpotModel?> getActiveSpotForUser(String userId) async {
    try {
      final query = await _collection
          .where('userId', isEqualTo: userId)
          .get();
      if (query.docs.isEmpty) return null;

      final now = DateTime.now();
      for (final doc in query.docs) {
        final spot = SpotModel.fromFirestore(doc);
        if (spot.expiresAt.isAfter(now)) {
          return spot;
        }
      }
      return null;
    } catch (e) {
      _log.w('getActiveSpotForUser error: $e');
      return null;
    }
  }

  // ── Retrieve a specific spot by ID ──────────────────────
  Future<SpotModel?> getSpotById(String spotId) async {
    try {
      final doc = await _collection.doc(spotId).get();
      if (!doc.exists) return null;
      return SpotModel.fromFirestore(doc);
    } catch (e) {
      _log.w('getSpotById error: $e');
      return null;
    }
  }

  // ── Delete older redundant spots with same nickname ───────
  Future<void> deleteOlderSpotsForNickname(
    String nickname, {
    String? keepSpotId,
  }) async {
    final trimmed = nickname.trim();
    if (trimmed.isEmpty) return;
    try {
      final query = await _collection
          .where('nickname', isEqualTo: trimmed)
          .get();
      for (final doc in query.docs) {
        if (keepSpotId != null && doc.id == keepSpotId) continue;
        await doc.reference.delete();
      }
      _log.i('Purged older duplicate spots for alias: $trimmed');
    } catch (e) {
      _log.w('deleteOlderSpotsForNickname error: $e');
    }
  }

  // ── Delete all existing spots for a user ───────────────────
  Future<void> deleteAllSpotsForUser(String userId) async {
    try {
      final query = await _collection
          .where('userId', isEqualTo: userId)
          .get();
      for (final doc in query.docs) {
        await doc.reference.delete();
      }
      _log.i('Cleared older spots for user: $userId');
    } catch (e) {
      _log.w('deleteAllSpotsForUser error: $e');
    }
  }
}
