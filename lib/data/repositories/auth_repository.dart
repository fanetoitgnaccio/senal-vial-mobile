import 'package:firebase_auth/firebase_auth.dart';
import '../../shared/utils/error_mapper.dart';

/// Repositorio de autenticación con Firebase Auth (RF-28).
class AuthRepository {
  AuthRepository({this._auth});

  FirebaseAuth? _auth;

  FirebaseAuth get _client => _auth ??= FirebaseAuth.instance;

  Stream<User?> authStateChanges() => _client.authStateChanges();

  User? get currentUser => _client.currentUser;

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      await _client.signOut();
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }
}
