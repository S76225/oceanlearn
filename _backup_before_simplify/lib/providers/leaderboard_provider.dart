import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

/// Streams public weekly and all-time leaderboard rankings without exposing emails.
class LeaderboardProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  StreamSubscription<List<PublicProfileModel>>? _sub;
  List<PublicProfileModel> _entries = [];
  bool _weeklyMode = false;
  bool _isLoading = true;
  String? _errorMessage;

  LeaderboardProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  List<PublicProfileModel> get entries => _entries;
  bool get weeklyMode => _weeklyMode;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void listen({bool weekly = false}) {
    _weeklyMode = weekly;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _sub?.cancel();
    _sub = _firestoreService
        .watchLeaderboard(weekly: weekly)
        .listen(
          (list) {
            _entries = list;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (e) {
            _isLoading = false;
            _errorMessage =
                'Unable to load leaderboard. Check Firestore indexes & rules.';
            debugPrint('LeaderboardProvider error: $e');
            notifyListeners();
          },
        );
  }

  void toggleMode(bool weekly) {
    if (_weeklyMode == weekly && _sub != null) return;
    listen(weekly: weekly);
  }

  void clear() {
    _sub?.cancel();
    _sub = null;
    _entries = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
