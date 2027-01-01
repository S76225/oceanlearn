import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/firebase_service.dart';

/// Manages email/password authentication and role (`user` or `admin`).
class AuthProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  StreamSubscription<User?>? _authSub;

  User? _user;
  String _userName = 'Explorer';
  String _userEmail = '';
  String _role = 'user';
  bool _isLoading = false;
  bool _firebaseReady = false;
  String _errorMessage = '';

  User? get user => _user;
  String? get uid => _user?.uid;
  String get userName => _userName;
  String get firstName =>
      _userName.trim().isEmpty ? 'Explorer' : _userName.trim().split(' ').first;
  String get userEmail => _userEmail;
  String get role => _role;
  bool get isAdmin => _role.toLowerCase() == 'admin';
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  bool get firebaseReady => _firebaseReady;
  String get errorMessage => _errorMessage;

  Future<void> initialize({required bool firebaseReady}) async {
    _firebaseReady = firebaseReady;
    if (!firebaseReady) {
      notifyListeners();
      return;
    }

    _user = _service.currentUser;
    if (_user != null) {
      _userName = _user!.displayName ?? 'Explorer';
      _userEmail = _user!.email ?? '';
      await loadProfile();
    }

    _authSub?.cancel();
    _authSub = _service.authStateChanges.listen((u) {
      _user = u;
      if (u != null) {
        _userName = u.displayName ?? _userName;
        _userEmail = u.email ?? _userEmail;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> loadProfile() async {
    if (_user == null) return;
    try {
      await _service.ensureUserDocuments(
        uid: _user!.uid,
        name: _user!.displayName ?? 'Ocean Explorer',
        email: _user!.email ?? '',
      );
      final data = await _service.getUserProfile(_user!.uid);
      _userName = data['name'] as String? ?? _user!.displayName ?? 'Explorer';
      _userEmail = data['email'] as String? ?? _user!.email ?? '';
      _role = (data['role'] as String? ?? 'user').toLowerCase();
      notifyListeners();
    } catch (e) {
      debugPrint('AuthProvider.loadProfile error: $e');
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _errorMessage = '';
    try {
      await _service.register(name, email, password);
      // Immediately log out so new registrations are required to sign in via Login screen.
      await _service.logout();
      _user = null;
      _userName = 'Explorer';
      _userEmail = '';
      _role = 'user';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = FirebaseService.friendlyError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = '';
    try {
      final cred = await _service.login(email, password);
      _user = cred.user;
      await loadProfile();
      return true;
    } catch (e) {
      _errorMessage = FirebaseService.friendlyError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateName(String newName) async {
    if (_user == null || newName.trim().isEmpty) return false;
    _setLoading(true);
    _errorMessage = '';
    try {
      await _service.updateUserName(_user!.uid, newName);
      _userName = newName.trim();
      return true;
    } catch (e) {
      _errorMessage = FirebaseService.friendlyError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    _userName = 'Explorer';
    _userEmail = '';
    _role = 'user';
    _errorMessage = '';
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
