import 'package:flutter/foundation.dart';
import '../core/constants/seed_lessons.dart';
import '../models/lesson_model.dart';
import '../services/firestore_service.dart';

/// Manages marine education lessons loaded from Firestore with offline seed fallback.
class LearningProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  List<LessonModel> _lessons = List.from(seedLessons);
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _showSavedOnly = false;
  bool _isLoading = false;
  String? _errorMessage;

  LearningProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  List<LessonModel> get allLessons => _lessons;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get showSavedOnly => _showSavedOnly;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLessons() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _lessons = await _firestoreService.fetchLessons();
    } catch (e) {
      _lessons = List.from(seedLessons);
      _errorMessage =
          null; // Graceful offline fallback using bundled curriculum.
      debugPrint('LearningProvider fallback to seed data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setShowSavedOnly(bool value) {
    _showSavedOnly = value;
    notifyListeners();
  }

  List<LessonModel> filteredLessons({List<String> bookmarkedIds = const []}) {
    return _lessons.where((l) {
      final matchesCat =
          _selectedCategory == 'All' || l.category == _selectedCategory;
      final matchesSaved = !_showSavedOnly || bookmarkedIds.contains(l.id);
      final matchesQuery =
          _searchQuery.isEmpty ||
          l.title.toLowerCase().contains(_searchQuery) ||
          l.category.toLowerCase().contains(_searchQuery) ||
          l.description.toLowerCase().contains(_searchQuery);
      return matchesCat && matchesSaved && matchesQuery;
    }).toList();
  }

  LessonModel? findById(String id) {
    for (final l in _lessons) {
      if (l.id == id) return l;
    }
    return null;
  }
}
