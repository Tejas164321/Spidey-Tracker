import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService(this._storage);

  final FirebaseStorage _storage;
  final _log = Logger();
  final _uuid = const Uuid();

  Reference get _spotsRef => _storage.ref().child('spots');

  /// Upload a spot image and return the public download URL.
  Future<String> uploadSpotImage(File imageFile, String userId) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _spotsRef.child(userId).child(fileName);

      final task = await ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      _log.i('Image uploaded: $url');
      return url;
    } catch (e) {
      _log.e('Image upload failed', error: e);
      rethrow;
    }
  }

  /// Delete a spot image by its URL.
  Future<void> deleteSpotImage(String imageUrl) async {
    try {
      await _storage.refFromURL(imageUrl).delete();
    } catch (e) {
      _log.w('Image delete failed (may already be gone)', error: e);
    }
  }
}
