import 'package:flutter/foundation.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Tracks user progress: completed lessons, activities, favourites,
/// quiz results, total points, level, and newly unlocked aquarium animals.
class ProgressProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  String? _uid;
  List<String> completedLessons = [];
  List<String> completedActivities = [];
  List<String> favouriteSpecies = [];
  List<QuizResult> quizHistory = [];
  String lastLessonId = '';
  int totalPoints = 0;
  int highestScore = 0;
  int totalQuizzes = 0;
  bool isLoading = false;

  // Optional one-time popup when a new aquarium creature unlocks
  AquariumCreature? newlyUnlockedCreature;

  String get userLevel => getUserLevel(totalPoints);
  List<AquariumCreature> get unlockedCreatures =>
      AquariumCreature.unlockedFor(totalPoints);
  AquariumCreature? get nextCreature =>
      AquariumCreature.nextLocked(totalPoints);

  void clearUnlockPopup() {
    newlyUnlockedCreature = null;
    notifyListeners();
  }

  Future<void> loadForUser(String uid) async {
    _uid = uid;
    isLoading = true;
    notifyListeners();
    try {
      final data = await _service.getUserProgress(uid);
      completedLessons = List<String>.from(
        data['completedLessons'] ?? const [],
      );
      completedActivities = List<String>.from(
        data['completedActivities'] ?? const [],
      );
      lastLessonId = data['lastLessonId'] as String? ?? '';
      totalPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      highestScore = (data['highestScore'] as num?)?.toInt() ?? 0;
      totalQuizzes = (data['totalQuizzes'] as num?)?.toInt() ?? 0;

      favouriteSpecies = await _service.getFavouriteSpecies(uid);
      quizHistory = await _service.getQuizHistory(uid);
    } catch (e) {
      debugPrint('ProgressProvider load error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLastLesson(String lessonId) async {
    if (_uid == null) return;
    lastLessonId = lessonId;
    notifyListeners();
    try {
      await _service.saveLastLesson(_uid!, lessonId);
    } catch (_) {}
  }

  /// Marks a lesson completed once and updates points atomically in Firestore.
  Future<bool> completeLesson(Lesson lesson) async {
    if (_uid == null) return false;
    final oldCount = unlockedCreatures.length;
    try {
      final awarded = await _service.completeItem(
        uid: _uid!,
        fieldName: 'completedLessons',
        itemId: lesson.id,
        points: lesson.points,
      );
      if (awarded) {
        completedLessons.add(lesson.id);
        totalPoints += lesson.points;
        _checkAquariumUnlock(oldCount);
        notifyListeners();
      }
      return awarded;
    } catch (_) {
      return false;
    }
  }

  /// Marks a self-reported conservation activity completed once in Firestore.
  Future<bool> completeActivity(ConservationActivity activity) async {
    if (_uid == null) return false;
    final oldCount = unlockedCreatures.length;
    try {
      final awarded = await _service.completeItem(
        uid: _uid!,
        fieldName: 'completedActivities',
        itemId: activity.id,
        points: activity.points,
      );
      if (awarded) {
        completedActivities.add(activity.id);
        totalPoints += activity.points;
        _checkAquariumUnlock(oldCount);
        notifyListeners();
      }
      return awarded;
    } catch (_) {
      return false;
    }
  }

  /// Saves quiz score and returns the bonus points earned (5 per improvement).
  Future<int> saveQuizResult(int score, int totalQuestions) async {
    if (_uid == null) return 0;
    final oldCount = unlockedCreatures.length;
    try {
      final earned = await _service.saveQuizResult(
        uid: _uid!,
        score: score,
        totalQuestions: totalQuestions,
      );
      totalQuizzes++;
      if (score > highestScore) highestScore = score;
      totalPoints += earned;
      quizHistory = await _service.getQuizHistory(_uid!);
      _checkAquariumUnlock(oldCount);
      notifyListeners();
      return earned;
    } catch (_) {
      return 0;
    }
  }

  /// DELETE CRUD: removes one quiz history record from Firestore.
  Future<void> deleteQuizResult(String resultId) async {
    try {
      await _service.deleteQuizResult(resultId);
      quizHistory.removeWhere((r) => r.id == resultId);
      notifyListeners();
    } catch (_) {}
  }

  /// CREATE / DELETE CRUD: adds or removes a species from favourites.
  Future<void> toggleFavourite(String speciesId) async {
    if (_uid == null) return;
    final isFav = favouriteSpecies.contains(speciesId);
    try {
      if (isFav) {
        await _service.removeFavouriteSpecies(_uid!, speciesId);
        favouriteSpecies.remove(speciesId);
      } else {
        await _service.addFavouriteSpecies(_uid!, speciesId);
        favouriteSpecies.add(speciesId);
      }
      notifyListeners();
    } catch (_) {}
  }

  void _checkAquariumUnlock(int oldUnlockedCount) {
    final nowUnlocked = unlockedCreatures;
    if (nowUnlocked.length > oldUnlockedCount) {
      newlyUnlockedCreature = nowUnlocked.last;
    }
  }

  void clear() {
    _uid = null;
    completedLessons = [];
    completedActivities = [];
    favouriteSpecies = [];
    quizHistory = [];
    lastLessonId = '';
    totalPoints = 0;
    highestScore = 0;
    totalQuizzes = 0;
    newlyUnlockedCreature = null;
    notifyListeners();
  }
}
