import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/achievement_model.dart';
import '../models/aquarium_model.dart';
import '../models/user_model.dart';
import '../models/quiz_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

/// Central state hub for user progress, streaks, achievements, aquarium unlocks,
/// quiz history, eco-impact records, and in-app notifications.
class ProgressProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  String? _uid;
  UserProgressModel _progress = UserProgressModel.empty('');
  List<QuizResultModel> _quizHistory = [];
  List<EcoImpactModel> _ecoImpacts = [];
  List<AppNotificationModel> _notifications = [];

  StreamSubscription<List<QuizResultModel>>? _quizSub;
  StreamSubscription<List<EcoImpactModel>>? _ecoSub;
  StreamSubscription<List<AppNotificationModel>>? _notifSub;

  AchievementModel? _pendingBadgePopup;
  AquariumCreature? _pendingAquariumPopup;
  bool _isLoading = false;
  String _errorMessage = '';

  ProgressProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  UserProgressModel get progress => _progress;
  List<QuizResultModel> get quizHistory => _quizHistory;
  List<EcoImpactModel> get ecoImpacts => _ecoImpacts;
  List<AppNotificationModel> get notifications => _notifications;
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  AchievementModel? get pendingBadgePopup => _pendingBadgePopup;
  AquariumCreature? get pendingAquariumPopup => _pendingAquariumPopup;

  int get totalPoints => _progress.totalPoints;
  String get level => UserLevelHelper.levelForPoints(totalPoints);
  int get currentStreak => _progress.currentStreak;
  List<AquariumCreature> get unlockedCreatures =>
      AquariumCreature.unlockedFor(totalPoints);
  AquariumCreature? get nextCreature =>
      AquariumCreature.nextLocked(totalPoints);

  void consumeBadgePopup() {
    _pendingBadgePopup = null;
    notifyListeners();
  }

  void consumeAquariumPopup() {
    _pendingAquariumPopup = null;
    notifyListeners();
  }

  Future<void> bindUser(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    _isLoading = true;
    notifyListeners();

    try {
      _progress = await _firestoreService.getUserProgress(uid);
    } catch (e) {
      _errorMessage = 'Unable to load progress data.';
      debugPrint('ProgressProvider.bindUser error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    _quizSub?.cancel();
    _quizSub = _firestoreService.watchQuizHistory(uid).listen((list) {
      _quizHistory = list;
      notifyListeners();
    });

    _ecoSub?.cancel();
    _ecoSub = _firestoreService.watchEcoImpact(uid).listen((list) {
      _ecoImpacts = list;
      notifyListeners();
    });

    _notifSub?.cancel();
    _notifSub = _firestoreService.watchNotifications(uid).listen((list) {
      _notifications = list;
      notifyListeners();
    });
  }

  Future<void> refresh() async {
    if (_uid == null) return;
    try {
      _progress = await _firestoreService.getUserProgress(_uid!);
      notifyListeners();
    } catch (e) {
      debugPrint('ProgressProvider.refresh error: $e');
    }
  }

  Future<void> markLessonOpened(String lessonId) async {
    if (_uid == null) return;
    _progress = UserProgressModel(
      userId: _progress.userId,
      completedLessons: _progress.completedLessons,
      completedActivities: _progress.completedActivities,
      bookmarkedLessons: _progress.bookmarkedLessons,
      favouriteSpecies: _progress.favouriteSpecies,
      bestQuizScores: _progress.bestQuizScores,
      totalPoints: _progress.totalPoints,
      weeklyPoints: _progress.weeklyPoints,
      highestScore: _progress.highestScore,
      latestScore: _progress.latestScore,
      totalQuizzes: _progress.totalQuizzes,
      totalQuizScoreSum: _progress.totalQuizScoreSum,
      currentStreak: _progress.currentStreak,
      longestStreak: _progress.longestStreak,
      lastActiveDate: _progress.lastActiveDate,
      lastOpenedLessonId: lessonId,
      weeklyActivity: _progress.weeklyActivity,
    );
    notifyListeners();
    try {
      await _firestoreService.setLastOpenedLesson(_uid!, lessonId);
    } catch (_) {}
  }

  Future<bool> completeLesson({
    required String lessonId,
    required int points,
    required UserModel? profile,
  }) async {
    if (_uid == null) return false;
    final oldPoints = _progress.totalPoints;
    final oldUnlockedBadges = _unlockedBadgeIds();
    final oldCreatures = AquariumCreature.unlockedFor(oldPoints).length;

    try {
      final result = await _firestoreService.completeLesson(
        uid: _uid!,
        lessonId: lessonId,
        points: points,
      );
      await refresh();

      if (result.awarded) {
        await _syncLeaderboard(profile);
        await _checkRewards(
          oldBadgeIds: oldUnlockedBadges,
          oldCreatureCount: oldCreatures,
        );
      }
      return result.awarded;
    } catch (e) {
      _errorMessage = 'Could not save lesson completion.';
      notifyListeners();
      return false;
    }
  }

  Future<({int pointsEarned, bool saved})> saveQuizAttempt({
    required String category,
    required String difficulty,
    required int score,
    required int totalQuestions,
    required UserModel? profile,
  }) async {
    if (_uid == null) return (pointsEarned: 0, saved: false);
    final oldPoints = _progress.totalPoints;
    final oldUnlockedBadges = _unlockedBadgeIds();
    final oldCreatures = AquariumCreature.unlockedFor(oldPoints).length;

    try {
      final res = await _firestoreService.saveQuizResult(
        uid: _uid!,
        category: category,
        difficulty: difficulty,
        score: score,
        totalQuestions: totalQuestions,
      );
      await refresh();
      await _syncLeaderboard(profile);
      await _checkRewards(
        oldBadgeIds: oldUnlockedBadges,
        oldCreatureCount: oldCreatures,
      );
      return (pointsEarned: res.pointsEarned, saved: true);
    } catch (e) {
      _errorMessage = 'Could not save quiz result.';
      notifyListeners();
      return (pointsEarned: 0, saved: false);
    }
  }

  Future<void> toggleBookmark(String lessonId) async {
    if (_uid == null) return;
    final add = !_progress.bookmarkedLessons.contains(lessonId);
    try {
      await _firestoreService.toggleBookmarkedLesson(_uid!, lessonId, add);
      await refresh();
    } catch (e) {
      debugPrint('toggleBookmark error: $e');
    }
  }

  Future<void> toggleFavouriteSpecies(String speciesId) async {
    if (_uid == null) return;
    final add = !_progress.favouriteSpecies.contains(speciesId);
    try {
      await _firestoreService.toggleFavouriteSpecies(_uid!, speciesId, add);
      await refresh();
    } catch (e) {
      debugPrint('toggleFavouriteSpecies error: $e');
    }
  }

  Future<bool> logEcoImpact({
    required String type,
    required double quantity,
    required String unit,
    String note = '',
  }) async {
    if (_uid == null) return false;
    try {
      await _firestoreService.addEcoImpact(
        userId: _uid!,
        type: type,
        quantity: quantity,
        unit: unit,
        note: note,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Unable to log activity.';
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteEcoImpact(String id) async {
    try {
      await _firestoreService.deleteEcoImpact(id);
    } catch (_) {}
  }

  Future<void> markNotificationRead(String id) async {
    try {
      await _firestoreService.markNotificationRead(id);
    } catch (_) {}
  }

  Future<void> markAllNotificationsRead() async {
    if (_uid == null) return;
    try {
      await _firestoreService.markAllNotificationsRead(_uid!);
    } catch (_) {}
  }

  Future<void> _syncLeaderboard(UserModel? profile) async {
    if (_uid == null || profile == null) return;
    try {
      await _firestoreService.syncPublicProfile(
        uid: _uid!,
        displayName: profile.name,
        avatarUrl: profile.photoUrl,
        totalPoints: _progress.totalPoints,
        weeklyPoints: _progress.weeklyPoints,
        visible: profile.showOnLeaderboard,
      );
    } catch (_) {}
  }

  Set<String> _unlockedBadgeIds() {
    final unlocked = <String>{};
    final aquariumCount =
        AquariumCreature.unlockedFor(_progress.totalPoints).length;
    for (final b in AchievementModel.allBadges) {
      final val = b.currentProgress(
        totalPoints: _progress.totalPoints,
        lessonsCompleted: _progress.completedLessons.length,
        quizzesAttempted: _progress.totalQuizzes,
        highestQuizScore: _progress.highestScore,
        quizTotalQuestions: 10,
        streakDays: _progress.currentStreak,
        challengesCompleted: _progress.completedActivities.length,
        aquariumUnlocked: aquariumCount,
      );
      if (val >= b.targetValue) unlocked.add(b.id);
    }
    return unlocked;
  }

  Future<void> _checkRewards({
    required Set<String> oldBadgeIds,
    required int oldCreatureCount,
  }) async {
    if (_uid == null) return;
    final newCreatures = AquariumCreature.unlockedFor(_progress.totalPoints);
    if (newCreatures.length > oldCreatureCount) {
      final unlocked = newCreatures.last;
      _pendingAquariumPopup = unlocked;
      await _firestoreService.addNotification(
        userId: _uid!,
        title: 'Aquarium Unlocked: ${unlocked.name}!',
        body:
            'You earned enough points to welcome ${unlocked.name} to your virtual aquarium.',
        type: 'aquarium',
      );
      await NotificationService.instance.showInstantNotification(
        id: unlocked.requiredPoints + 100,
        title: 'New Aquarium Friend Unlocked!',
        body: '${unlocked.name} is now swimming in your OceanLearn Aquarium.',
      );
    }

    final newBadges = _unlockedBadgeIds();
    for (final id in newBadges) {
      if (!oldBadgeIds.contains(id)) {
        final badge = AchievementModel.allBadges.firstWhere((b) => b.id == id);
        _pendingBadgePopup = badge;
        await _firestoreService.saveUnlockedAchievement(
          uid: _uid!,
          badgeId: badge.id,
        );
        await _firestoreService.addNotification(
          userId: _uid!,
          title: 'Achievement Unlocked: ${badge.title}',
          body: badge.description,
          type: 'achievement',
        );
        break;
      }
    }
    notifyListeners();
  }

  bool isBadgeUnlocked(AchievementModel badge) {
    final val = badge.currentProgress(
      totalPoints: _progress.totalPoints,
      lessonsCompleted: _progress.completedLessons.length,
      quizzesAttempted: _progress.totalQuizzes,
      highestQuizScore: _progress.highestScore,
      quizTotalQuestions: 10,
      streakDays: _progress.currentStreak,
      challengesCompleted: _progress.completedActivities.length,
      aquariumUnlocked: unlockedCreatures.length,
    );
    return val >= badge.targetValue;
  }

  int badgeProgressValue(AchievementModel badge) {
    return badge.currentProgress(
      totalPoints: _progress.totalPoints,
      lessonsCompleted: _progress.completedLessons.length,
      quizzesAttempted: _progress.totalQuizzes,
      highestQuizScore: _progress.highestScore,
      quizTotalQuestions: 10,
      streakDays: _progress.currentStreak,
      challengesCompleted: _progress.completedActivities.length,
      aquariumUnlocked: unlockedCreatures.length,
    );
  }

  void clear() {
    _quizSub?.cancel();
    _ecoSub?.cancel();
    _notifSub?.cancel();
    _uid = null;
    _progress = UserProgressModel.empty('');
    _quizHistory = [];
    _ecoImpacts = [];
    _notifications = [];
    _pendingBadgePopup = null;
    _pendingAquariumPopup = null;
    _errorMessage = '';
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _quizSub?.cancel();
    _ecoSub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}
