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
            .toList());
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

  // ── Check if user already has active spot ─────────────────
  Future<SpotModel?> getActiveSpotForUser(String userId) async {
    final now = Timestamp.fromDate(DateTime.now());
    final query = await _collection
        .where('userId', isEqualTo: userId)
        .where('expiresAt', isGreaterThan: now)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return SpotModel.fromFirestore(query.docs.first);
  }
}
