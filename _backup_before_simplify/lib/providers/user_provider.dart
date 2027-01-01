import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Holds the active user's Firestore profile, role (user/admin), and preferences.
class UserProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  UserModel? _profile;
  bool _isLoading = false;
  String _errorMessage = '';

  UserProvider({
    FirestoreService? firestoreService,
    StorageService? storageService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _storageService = storageService ?? StorageService();

  UserModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isAdmin => _profile?.isAdmin ?? false;
  String get displayName => _profile?.name ?? 'Explorer';
  String get firstName => _profile?.firstName ?? 'Explorer';

  Future<void> loadProfile(
    String uid, {
    String? fallbackName,
    String? fallbackEmail,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final fetched = await _firestoreService.getUser(uid);
      if (fetched != null) {
        _profile = fetched;
      } else {
        await _firestoreService.ensureUserDocuments(
          uid: uid,
          name: fallbackName ?? 'Ocean Explorer',
          email: fallbackEmail ?? '',
        );
        _profile = await _firestoreService.getUser(uid);
      }
    } catch (e) {
      _errorMessage = 'Unable to load your profile. Please retry.';
      debugPrint('UserProvider.loadProfile error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    bool? showOnLeaderboard,
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
  }) async {
    if (_profile == null || _isLoading) return false;
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      await _firestoreService.updateUserProfile(
        uid: _profile!.uid,
        name: name,
        showOnLeaderboard: showOnLeaderboard,
        notificationsEnabled: notificationsEnabled,
        dailyReminderEnabled: dailyReminderEnabled,
      );
      _profile = _profile!.copyWith(
        name: name.trim(),
        showOnLeaderboard: showOnLeaderboard,
        notificationsEnabled: notificationsEnabled,
        dailyReminderEnabled: dailyReminderEnabled,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Unable to update profile. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfilePhoto(Uint8List bytes) async {
    if (_profile == null || _isLoading) return false;
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final url = await _storageService.uploadProfilePhoto(
        uid: _profile!.uid,
        bytes: bytes,
      );
      await _firestoreService.updateUserProfile(
        uid: _profile!.uid,
        name: _profile!.name,
        photoUrl: url,
      );
      _profile = _profile!.copyWith(photoUrl: url);
      return true;
    } catch (e) {
      _errorMessage =
          'Could not upload profile photo. Check Firebase Storage setup.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _profile = null;
    _errorMessage = '';
    _isLoading = false;
    notifyListeners();
  }
}
