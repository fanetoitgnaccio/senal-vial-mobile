import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/firebase_bootstrap.dart';
import '../../shared/utils/error_mapper.dart';

/// Controlador global de autenticación (RF-28).
class AuthController extends ChangeNotifier {
  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    if (FirebaseBootstrap.isReady) {
      _currentUser = _repository.currentUser;
      _subscription = _repository.authStateChanges().listen((user) {
        _currentUser = user;
        notifyListeners();
      });
    }
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _subscription;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get userEmail => _currentUser?.email ?? 'Técnico';
  String get userUid => _currentUser?.uid ?? '';

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (!FirebaseBootstrap.isReady) {
      _errorMessage = FirebaseBootstrap.errorMessage ??
          'Firebase no está configurado en este entorno.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cred = await _repository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _currentUser = cred.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = ErrorMapper.toUserMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (!FirebaseBootstrap.isReady) {
      _currentUser = null;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.signOut();
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
