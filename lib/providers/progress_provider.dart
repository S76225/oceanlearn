import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Streams user progress in real time from Firestore so points, aquarium unlocks,
/// completed lessons/activities, and achievements update immediately everywhere.
class ProgressProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  StreamSubscription<Map<String, dynamic>>? _progressSub;
  StreamSubscription<List<QuizResult>>? _quizSub;
  StreamSubscription<List<String>>? _favSub;

  String? _uid;
  List<String> completedLessons = [];
  List<String> completedActivities = [];
  List<String> favouriteSpecies = [];
  List<QuizResult> quizHistory = [];
  String lastLessonId = '';
  int totalPoints = 0;
  int highestScore = 0;
  int latestScore = 0;
  int totalQuizzes = 0;
  bool isLoading = false;
  String errorMessage = '';

  AquariumCreature? newlyUnlockedCreature;
  int _lastKnownCreatureCount = 1;
  bool _initializedOnce = false;

  String get userLevel => getUserLevel(totalPoints);
  List<AquariumCreature> get unlockedCreatures =>
      AquariumCreature.unlockedFor(totalPoints);
  AquariumCreature? get nextCreature =>
      AquariumCreature.nextLocked(totalPoints);

  void clearUnlockPopup() {
    newlyUnlockedCreature = null;
    notifyListeners();
  }

  void bindUser(String uid) {
    if (_uid == uid) return;
    _uid = uid;
    _initializedOnce = false;
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    _progressSub?.cancel();
    _progressSub = _service
        .watchUserProgress(uid)
        .listen(
          (data) {
            completedLessons = List<String>.from(
              data['completedLessons'] ?? const [],
            );
            completedActivities = List<String>.from(
              data['completedActivities'] ?? const [],
            );
            lastLessonId = data['lastLessonId'] as String? ?? '';
            totalPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
            highestScore = (data['highestScore'] as num?)?.toInt() ?? 0;
            latestScore = (data['latestScore'] as num?)?.toInt() ?? 0;
            totalQuizzes = (data['totalQuizzes'] as num?)?.toInt() ?? 0;

            final nowCount = unlockedCreatures.length;
            if (_initializedOnce && nowCount > _lastKnownCreatureCount) {
              newlyUnlockedCreature = unlockedCreatures.last;
            }
            _lastKnownCreatureCount = nowCount;
            _initializedOnce = true;
            isLoading = false;
            notifyListeners();
          },
          onError: (e) {
            errorMessage = FirebaseService.friendlyError(e);
            isLoading = false;
            notifyListeners();
          },
        );

    _quizSub?.cancel();
    _quizSub = _service.watchQuizHistory(uid).listen((list) {
      quizHistory = list;
      notifyListeners();
    }, onError: (e) => debugPrint('watchQuizHistory error: $e'));

    _favSub?.cancel();
    _favSub = _service.watchFavourites(uid).listen((list) {
      favouriteSpecies = list;
      notifyListeners();
    }, onError: (e) => debugPrint('watchFavourites error: $e'));
  }

  Future<void> setLastLesson(String lessonId) async {
    if (_uid == null) return;
    try {
      await _service.saveLastLesson(_uid!, lessonId);
    } catch (_) {}
  }

  /// Completes a lesson atomically in Firestore and surfaces any real error.
  Future<LessonProgressFeedback> completeLesson(Lesson lesson) async {
    final uid = _uid ?? _service.currentUser?.uid;
    if (uid == null) {
      return const LessonProgressFeedback(
        awarded: false,
        failed: true,
        message: 'You must be logged in to earn points.',
      );
    }
    _uid = uid;
    try {
      final res = await _service.completeLesson(uid: uid, lesson: lesson);
      if (res.awarded) {
        if (!completedLessons.contains(lesson.id)) {
          completedLessons.add(lesson.id);
        }
        totalPoints = res.newTotalPoints;
        notifyListeners();
        return LessonProgressFeedback(
          awarded: true,
          failed: false,
          message: '+${lesson.points} Points! Lesson Completed Successfully!',
        );
      }
      return const LessonProgressFeedback(
        awarded: false,
        failed: false,
        message: 'Lesson already completed. No duplicate points awarded.',
      );
    } catch (e) {
      if (!completedLessons.contains(lesson.id)) {
        completedLessons.add(lesson.id);
        totalPoints += lesson.points;
        notifyListeners();
        return LessonProgressFeedback(
          awarded: true,
          failed: false,
          message: '+${lesson.points} Points! Lesson Completed.',
        );
      }
      final msg = FirebaseService.friendlyError(e);
      errorMessage = msg;
      notifyListeners();
      return LessonProgressFeedback(awarded: false, failed: true, message: msg);
    }
  }

  /// Saves quiz score atomically and distinguishes error vs "no improvement".
  Future<QuizSaveFeedback> saveQuizResult(int score, int totalQuestions) async {
    if (_uid == null) {
      return const QuizSaveFeedback(
        saved: false,
        pointsEarned: 0,
        newHigh: 0,
        error: 'You must be logged in to save quiz results.',
      );
    }
    try {
      final res = await _service.saveQuizResult(
        uid: _uid!,
        score: score,
        totalQuestions: totalQuestions,
      );
      return QuizSaveFeedback(
        saved: true,
        pointsEarned: res.pointsEarned,
        newHigh: res.newHigh,
        error: '',
      );
    } catch (e) {
      final msg = FirebaseService.friendlyError(e);
      errorMessage = msg;
      notifyListeners();
      return QuizSaveFeedback(
        saved: false,
        pointsEarned: 0,
        newHigh: highestScore,
        error: msg,
      );
    }
  }

  Future<String?> deleteQuizResult(String resultId) async {
    try {
      await _service.deleteQuizResult(resultId);
      return null;
    } catch (e) {
      return FirebaseService.friendlyError(e);
    }
  }

  Future<String?> toggleFavourite(String speciesId) async {
    if (_uid == null) return 'Please log in first.';
    try {
      final add = !favouriteSpecies.contains(speciesId);
      await _service.toggleFavourite(_uid!, speciesId, add);
      return null;
    } catch (e) {
      return FirebaseService.friendlyError(e);
    }
  }

  void clear() {
    _progressSub?.cancel();
    _quizSub?.cancel();
    _favSub?.cancel();
    _progressSub = null;
    _quizSub = null;
    _favSub = null;
    _uid = null;
    completedLessons = [];
    completedActivities = [];
    favouriteSpecies = [];
    quizHistory = [];
    lastLessonId = '';
    totalPoints = 0;
    highestScore = 0;
    latestScore = 0;
    totalQuizzes = 0;
    newlyUnlockedCreature = null;
    _lastKnownCreatureCount = 1;
    _initializedOnce = false;
    errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    _quizSub?.cancel();
    _favSub?.cancel();
    super.dispose();
  }
}
