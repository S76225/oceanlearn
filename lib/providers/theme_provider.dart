import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

/// Persists Light / Dark theme preference using Cloud Firestore (`users/{uid}.darkMode`)
/// instead of third-party local storage packages, keeping state via ChangeNotifier.
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  /// Loads theme preference from the user's Firestore profile if logged in.
  Future<void> loadPreference({String? uid}) async {
    if (uid == null || uid.isEmpty) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      final data = doc.data();
      if (data != null && data['darkMode'] is bool) {
        _isDarkMode = data['darkMode'] as bool;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ThemeProvider.loadPreference error: $e');
    }
  }

  /// Updates theme immediately and saves to Cloud Firestore when [uid] is provided.
  Future<void> toggleDarkMode(bool value, {String? uid}) async {
    _isDarkMode = value;
    notifyListeners();
    if (uid == null || uid.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .set({'darkMode': value}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('ThemeProvider.toggleDarkMode error: $e');
    }
  }
}
