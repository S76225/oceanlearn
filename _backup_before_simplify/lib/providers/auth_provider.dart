import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Manages Firebase authentication state, onboarding completion, and session lifecycle.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  StreamSubscription<User?>? _authSub;
  User? _user;
  bool _isLoading = false;
  bool _onboardingDone = false;
  bool _firebaseReady = false;
  String? _initError;
  String _errorMessage = '';

  AuthProvider({AuthService? authService, FirestoreService? firestoreService})
    : _authService = authService ?? AuthService(),
      _firestoreService = firestoreService ?? FirestoreService();

  User? get user => _user;
  String? get uid => _user?.uid;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  bool get onboardingDone => _onboardingDone;
  bool get firebaseReady => _firebaseReady;
  String? get initError => _initError;
  String get errorMessage => _errorMessage;

  Future<void> initialize({
    required bool firebaseInitialized,
    String? error,
  }) async {
    _firebaseReady = firebaseInitialized;
    _initError = error;

    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

    if (firebaseInitialized) {
      _user = _authService.currentUser;
      _authSub?.cancel();
      _authSub = _authService.authStateChanges.listen((u) {
        _user = u;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingDone, true);
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_isLoading) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      final cred = await _authService.registerWithEmail(
        name: name,
        email: email,
        password: password,
      );
      final u = cred.user;
      if (u != null) {
        await _firestoreService.ensureUserDocuments(
          uid: u.uid,
          name: name,
          email: email,
        );
        _user = u;
      }
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    if (_isLoading) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      final cred = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final u = cred.user;
      if (u != null) {
        await _firestoreService.ensureUserDocuments(
          uid: u.uid,
          name: u.displayName ?? 'Ocean Explorer',
          email: u.email ?? email,
          photoUrl: u.photoURL ?? '',
        );
        _user = u;
      }
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    if (_isLoading) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred == null) {
        return false; // User cancelled.
      }
      final u = cred.user;
      if (u != null) {
        await _firestoreService.ensureUserDocuments(
          uid: u.uid,
          name: u.displayName ?? 'Ocean Explorer',
          email: u.email ?? '',
          photoUrl: u.photoURL ?? '',
        );
        _user = u;
      }
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    if (_isLoading) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resendVerificationEmail() async {
    _errorMessage = '';
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    }
  }

  Future<bool> refreshVerificationStatus() async {
    try {
      await _authService.reloadCurrentUser();
      _user = _authService.currentUser;
      notifyListeners();
      return _user?.emailVerified ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_isLoading) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteAccount({String? password}) async {
    if (_isLoading || _user == null) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      final uid = _user!.uid;
      final isPasswordProvider = _user!.providerData.any(
        (p) => p.providerId == 'password',
      );
      await _firestoreService.deleteUserData(uid);
      if (isPasswordProvider && password != null) {
        await _authService.deleteAccountWithPassword(password);
      } else {
        await _authService.deleteGoogleAccount();
      }
      _user = null;
      return true;
    } catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _user = null;
      _errorMessage = '';
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
