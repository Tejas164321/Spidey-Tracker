import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_env.dart';

/// Handles all image uploads/deletes via Cloudinary REST API.
/// Uses SIGNED uploads so no public upload preset is needed.
class CloudinaryService {
  CloudinaryService() : _dio = Dio() {
    _dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 60);
  }

  final Dio _dio;
  final _log = Logger();
  final _uuid = const Uuid();

  // ── Upload ─────────────────────────────────────────────────
  /// Upload [imageFile] to Cloudinary under the `spots/` folder.
  /// Returns the secure HTTPS URL of the uploaded image.
  Future<String> uploadSpotImage(File imageFile, String userId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final publicId = 'spots/$userId/${_uuid.v4()}';
      const folder = 'spidey_tracker/spots';

      // Build signature: SHA-1 of alphabetical params: "folder=...&public_id=...&timestamp=...&secret"
      final signaturePayload =
          'folder=$folder&public_id=$publicId&timestamp=$timestamp${AppEnv.cloudinaryApiSecret}';
      final signature = sha1
          .convert(utf8.encode(signaturePayload))
          .toString();

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: '$publicId.jpg',
        ),
        'api_key':   AppEnv.cloudinaryApiKey,
        'timestamp': timestamp.toString(),
        'public_id': publicId,
        'signature': signature,
        'folder':    folder,
      });

      final response = await _dio.post(
        AppEnv.cloudinaryUploadUrl,
        data: formData,
      );

      final url = response.data['secure_url'] as String;
      _log.i('Cloudinary upload OK: $url');
      return url;
    } on DioException catch (e) {
      _log.e(
        'Cloudinary upload failed',
        error: e.response?.data ?? e.message,
      );
      rethrow;
    } catch (e) {
      _log.e('Cloudinary upload unexpected error', error: e);
      rethrow;
    }
  }

  // ── Delete ─────────────────────────────────────────────────
  /// Delete an image from Cloudinary by its public ID.
  /// The public ID is embedded in the URL path.
  Future<void> deleteSpotImage(String imageUrl) async {
    try {
      // Extract public_id from URL:
      // https://res.cloudinary.com/<cloud>/image/upload/v.../spidey_tracker/spots/<userId>/<uuid>.jpg
      final uri = Uri.parse(imageUrl);
      final segments = uri.pathSegments;
      // Find 'upload' segment and take everything after the version segment
      final uploadIdx = segments.indexOf('upload');
      if (uploadIdx == -1) return;

      // Skip version segment (e.g. "v1234567890")
      final afterUpload = segments.sublist(uploadIdx + 1);
      final versionSkipped = afterUpload.first.startsWith('v')
          ? afterUpload.sublist(1)
          : afterUpload;

      // Remove file extension
      final withoutExt = versionSkipped.last.contains('.')
          ? [...versionSkipped.sublist(0, versionSkipped.length - 1),
              versionSkipped.last.split('.').first]
          : versionSkipped;
      final publicId = withoutExt.join('/');

      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final signaturePayload =
          'public_id=$publicId&timestamp=$timestamp${AppEnv.cloudinaryApiSecret}';
      final signature = sha1
          .convert(utf8.encode(signaturePayload))
          .toString();

      final destroyUrl =
          'https://api.cloudinary.com/v1_1/${AppEnv.cloudinaryCloudName}/image/destroy';

      await _dio.post(destroyUrl, data: {
        'public_id': publicId,
        'api_key':   AppEnv.cloudinaryApiKey,
        'timestamp': timestamp.toString(),
        'signature': signature,
      });

      _log.i('Cloudinary delete OK: $publicId');
    } catch (e) {
      _log.w('Cloudinary delete failed (may already be gone)', error: e);
    }
  }
}
