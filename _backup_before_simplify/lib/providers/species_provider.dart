import 'package:flutter/foundation.dart';
import '../core/constants/seed_species.dart';
import '../models/species_model.dart';
import '../services/firestore_service.dart';

/// Manages the marine species explorer with search, category, status, and Malaysia filters.
class SpeciesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  List<SpeciesModel> _species = List.from(seedSpecies);
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  String _searchQuery = '';
  bool _malaysiaOnly = false;
  bool _favouritesOnly = false;
  bool _isGridView = true;
  bool _isLoading = false;

  SpeciesProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  List<SpeciesModel> get allSpecies => _species;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;
  bool get malaysiaOnly => _malaysiaOnly;
  bool get favouritesOnly => _favouritesOnly;
  bool get isGridView => _isGridView;
  bool get isLoading => _isLoading;

  Future<void> loadSpecies() async {
    _isLoading = true;
    notifyListeners();
    try {
      _species = await _firestoreService.fetchSpecies();
    } catch (e) {
      _species = List.from(seedSpecies);
      debugPrint('SpeciesProvider fallback to seed data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  SpeciesModel get speciesOfTheDay {
    if (_species.isEmpty) return seedSpecies.first;
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _species[dayOfYear.abs() % _species.length];
  }

  void setCategory(String value) {
    _selectedCategory = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _selectedStatus = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  void setMalaysiaOnly(bool value) {
    _malaysiaOnly = value;
    notifyListeners();
  }

  void setFavouritesOnly(bool value) {
    _favouritesOnly = value;
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  List<SpeciesModel> filteredSpecies({List<String> favouriteIds = const []}) {
    return _species.where((s) {
      final matchesCat =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      final matchesStatus =
          _selectedStatus == 'All' || s.status == _selectedStatus;
      final matchesMy = !_malaysiaOnly || s.foundInMalaysia;
      final matchesFav = !_favouritesOnly || favouriteIds.contains(s.id);
      final matchesQuery =
          _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(_searchQuery) ||
          s.scientificName.toLowerCase().contains(_searchQuery) ||
          s.category.toLowerCase().contains(_searchQuery);
      return matchesCat &&
          matchesStatus &&
          matchesMy &&
          matchesFav &&
          matchesQuery;
    }).toList();
  }
}
