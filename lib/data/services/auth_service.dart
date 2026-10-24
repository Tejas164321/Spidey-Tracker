import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;
  final _log = Logger();

  User? get currentUser => _auth.currentUser;
  String? get uid => _auth.currentUser?.uid;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in anonymously — creates a persistent anonymous account.
  Future<User?> signInAnonymously() async {
    try {
      if (_auth.currentUser != null) return _auth.currentUser;
      final cred = await _auth.signInAnonymously();
      _log.i('Signed in anonymously: ${cred.user?.uid}');
      return cred.user;
    } catch (e) {
      _log.w('Anonymous sign-in failed (check Firebase Console Anonymous Auth): $e');
      return null;
    }
  }

  Future<void> signOut() async => _auth.signOut();
}
