import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/spot_model.dart';

class SpotRepository {
  SpotRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final _log = Logger();

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('spots');

  // ── Stream of active (non-expired) spots ──────────────────
  Stream<List<SpotModel>> watchActiveSpots() {
    final now = Timestamp.fromDate(DateTime.now());
    return _collection
        .where('expiresAt', isGreaterThan: now)
        .orderBy('expiresAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map(SpotModel.fromFirestore)
            .where((s) => !s.isExpired)
            .toList())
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

  // ── Update image URL after upload ─────────────────────────
  Future<void> updateSpotImage(String spotId, String imageUrl) async {
    await _collection.doc(spotId).update({'imageUrl': imageUrl});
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
