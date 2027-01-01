import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/seed_challenges.dart';
import '../core/constants/seed_lessons.dart';
import '../core/constants/seed_quiz.dart';
import '../core/constants/seed_species.dart';
import '../core/utils/ocean_utils.dart';
import '../models/achievement_model.dart';
import '../models/challenge_model.dart';
import '../models/lesson_model.dart';
import '../models/quiz_model.dart';
import '../models/species_model.dart';
import '../models/user_model.dart';

/// Centralized Cloud Firestore repository handling CRUD operations,
/// atomic reward transactions, leaderboard synchronization, and admin tasks.
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ── User & Profile CRUD ─────────────────────────────────────────────────

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(AppConstants.colUsers).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  /// Creates the initial user profile, public leaderboard entry, and progress doc.
  /// Role is intentionally locked to 'user' on client writes (never 'admin').
  Future<void> ensureUserDocuments({
    required String uid,
    required String name,
    required String email,
    String photoUrl = '',
  }) async {
    final userRef = _db.collection(AppConstants.colUsers).doc(uid);
    final existing = await userRef.get();
    if (existing.exists) return;

    final batch = _db.batch();
    batch.set(userRef, {
      'uid': uid,
      'name': name.trim().isEmpty ? 'Ocean Explorer' : name.trim(),
      'email': email.trim(),
      'photoUrl': photoUrl,
      'role': 'user',
      'showOnLeaderboard': true,
      'notificationsEnabled': true,
      'dailyReminderEnabled': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(_db.collection(AppConstants.colUserProgress).doc(uid), {
      'userId': uid,
      'completedLessons': <String>[],
      'completedActivities': <String>[],
      'bookmarkedLessons': <String>[],
      'favouriteSpecies': <String>[],
      'bestQuizScores': <String, int>{},
      'totalPoints': 0,
      'weeklyPoints': 0,
      'highestScore': 0,
      'latestScore': 0,
      'totalQuizzes': 0,
      'totalQuizScoreSum': 0,
      'currentStreak': 0,
      'longestStreak': 0,
      'lastActiveDate': '',
      'lastOpenedLessonId': '',
      'weeklyActivity': <String, int>{},
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(_db.collection(AppConstants.colPublicProfiles).doc(uid), {
      'uid': uid,
      'displayName': name.trim().isEmpty ? 'Ocean Explorer' : name.trim(),
      'avatarUrl': photoUrl,
      'totalPoints': 0,
      'weeklyPoints': 0,
      'level': 'Beginner',
      'visible': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? photoUrl,
    bool? showOnLeaderboard,
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
  }) async {
    final userUpdate = <String, dynamic>{
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final publicUpdate = <String, dynamic>{
      'displayName': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (photoUrl != null) {
      userUpdate['photoUrl'] = photoUrl;
      publicUpdate['avatarUrl'] = photoUrl;
    }
    if (showOnLeaderboard != null) {
      userUpdate['showOnLeaderboard'] = showOnLeaderboard;
      publicUpdate['visible'] = showOnLeaderboard;
    }
    if (notificationsEnabled != null) {
      userUpdate['notificationsEnabled'] = notificationsEnabled;
    }
    if (dailyReminderEnabled != null) {
      userUpdate['dailyReminderEnabled'] = dailyReminderEnabled;
    }

    final batch = _db.batch();
    batch.set(
      _db.collection(AppConstants.colUsers).doc(uid),
      userUpdate,
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection(AppConstants.colPublicProfiles).doc(uid),
      publicUpdate,
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<UserProgressModel> getUserProgress(String uid) async {
    final doc =
        await _db.collection(AppConstants.colUserProgress).doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      return UserProgressModel.empty(uid);
    }
    return UserProgressModel.fromMap(doc.data()!, uid);
  }

  /// Syncs public leaderboard snapshot when points or profile update.
  Future<void> syncPublicProfile({
    required String uid,
    required String displayName,
    required String avatarUrl,
    required int totalPoints,
    required int weeklyPoints,
    required bool visible,
  }) async {
    await _db.collection(AppConstants.colPublicProfiles).doc(uid).set({
      'uid': uid,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'totalPoints': totalPoints,
      'weeklyPoints': weeklyPoints,
      'level': UserLevelHelper.levelForPoints(totalPoints),
      'visible': visible,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ── Lessons, Species, Quiz Questions, Challenges (Read) ─────────────────

  Future<List<LessonModel>> fetchLessons() async {
    final snap = await _db.collection(AppConstants.colLessons).get();
    if (snap.docs.isEmpty) return List.from(seedLessons);
    return snap.docs.map((d) => LessonModel.fromMap(d.data(), d.id)).toList();
  }

  Future<List<SpeciesModel>> fetchSpecies() async {
    final snap = await _db.collection(AppConstants.colSpecies).get();
    if (snap.docs.isEmpty) return List.from(seedSpecies);
    return snap.docs.map((d) => SpeciesModel.fromMap(d.data(), d.id)).toList();
  }

  Future<List<QuizQuestionModel>> fetchQuizQuestions() async {
    final snap = await _db.collection(AppConstants.colQuizQuestions).get();
    if (snap.docs.isEmpty) return List.from(seedQuizQuestions);
    return snap.docs
        .map((d) => QuizQuestionModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<List<ChallengeModel>> fetchChallenges() async {
    final snap = await _db.collection(AppConstants.colChallenges).get();
    if (snap.docs.isEmpty) return List.from(seedChallenges);
    return snap.docs
        .map((d) => ChallengeModel.fromMap(d.data(), d.id))
        .toList();
  }

  /// Safely imports bundled educational content into Firestore without duplicating
  /// or overwriting existing customized documents.
  Future<Map<String, int>> seedDatabaseIfMissing() async {
    final counts = <String, int>{
      'lessons': 0,
      'species': 0,
      'quizQuestions': 0,
      'challenges': 0,
      'dailyFacts': 0,
    };

    Future<void> seedCollection<T>(
      String col,
      List<T> items,
      String Function(T) getId,
      Map<String, dynamic> Function(T) toMap,
      String key,
    ) async {
      final existing = await _db.collection(col).get();
      final existingIds = existing.docs.map((d) => d.id).toSet();
      WriteBatch batch = _db.batch();
      int ops = 0;

      for (final item in items) {
        final id = getId(item);
        if (existingIds.contains(id)) continue;
        batch.set(_db.collection(col).doc(id), toMap(item));
        counts[key] = (counts[key] ?? 0) + 1;
        ops++;
        if (ops >= 400) {
          await batch.commit();
          batch = _db.batch();
          ops = 0;
        }
      }
      if (ops > 0) await batch.commit();
    }

    await seedCollection<LessonModel>(
      AppConstants.colLessons,
      seedLessons,
      (l) => l.id,
      (l) => l.toMap(),
      'lessons',
    );
    await seedCollection<SpeciesModel>(
      AppConstants.colSpecies,
      seedSpecies,
      (s) => s.id,
      (s) => s.toMap(),
      'species',
    );
    await seedCollection<QuizQuestionModel>(
      AppConstants.colQuizQuestions,
      seedQuizQuestions,
      (q) => q.id,
      (q) => q.toMap(),
      'quizQuestions',
    );
    await seedCollection<ChallengeModel>(
      AppConstants.colChallenges,
      seedChallenges,
      (c) => c.id,
      (c) => c.toMap(),
      'challenges',
    );

    final factsSnap = await _db.collection(AppConstants.colDailyFacts).get();
    final existingFactIds = factsSnap.docs.map((d) => d.id).toSet();
    final factBatch = _db.batch();
    int factOps = 0;
    for (int i = 0; i < dailyOceanFacts.length; i++) {
      final id = 'fact_${i + 1}';
      if (existingFactIds.contains(id)) continue;
      factBatch.set(_db.collection(AppConstants.colDailyFacts).doc(id), {
        'id': id,
        'fact': dailyOceanFacts[i],
        'order': i + 1,
      });
      counts['dailyFacts'] = (counts['dailyFacts'] ?? 0) + 1;
      factOps++;
    }
    if (factOps > 0) await factBatch.commit();

    return counts;
  }

  // ── Bookmarks, Favourites & Last Lesson ─────────────────────────────────

  Future<void> setLastOpenedLesson(String uid, String lessonId) async {
    await _db.collection(AppConstants.colUserProgress).doc(uid).set({
      'userId': uid,
      'lastOpenedLessonId': lessonId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> toggleBookmarkedLesson(
    String uid,
    String lessonId,
    bool add,
  ) async {
    await _db.collection(AppConstants.colUserProgress).doc(uid).set({
      'userId': uid,
      'bookmarkedLessons':
          add
              ? FieldValue.arrayUnion([lessonId])
              : FieldValue.arrayRemove([lessonId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final bmRef = _db
        .collection(AppConstants.colUserBookmarks)
        .doc('${uid}_$lessonId');
    if (add) {
      await bmRef.set({
        'userId': uid,
        'lessonId': lessonId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await bmRef.delete();
    }
  }

  Future<void> toggleFavouriteSpecies(
    String uid,
    String speciesId,
    bool add,
  ) async {
    await _db.collection(AppConstants.colUserProgress).doc(uid).set({
      'userId': uid,
      'favouriteSpecies':
          add
              ? FieldValue.arrayUnion([speciesId])
              : FieldValue.arrayRemove([speciesId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ── Atomic Rewards: Lesson & Quiz ───────────────────────────────────────

  /// Marks a lesson complete and awards points once via an atomic transaction.
  Future<({bool awarded, int newTotalPoints, int newStreak})> completeLesson({
    required String uid,
    required String lessonId,
    required int points,
  }) async {
    final progressRef = _db.collection(AppConstants.colUserProgress).doc(uid);
    final txRef = _db
        .collection(AppConstants.colRewardTransactions)
        .doc('${uid}_lesson_$lessonId');

    return _db.runTransaction((tx) async {
      final snap = await tx.get(progressRef);
      final data = snap.data() ?? {};
      final completed = List<String>.from(data['completedLessons'] ?? const []);
      if (completed.contains(lessonId)) {
        return (
          awarded: false,
          newTotalPoints: (data['totalPoints'] as num?)?.toInt() ?? 0,
          newStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
        );
      }

      completed.add(lessonId);
      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      final oldWeekly = (data['weeklyPoints'] as num?)?.toInt() ?? 0;
      final newTotal = oldPoints + points;

      final streakInfo = OceanDateUtils.computeStreak(
        currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
        lastActiveDate: data['lastActiveDate'] as String? ?? '',
      );
      final longest = (data['longestStreak'] as num?)?.toInt() ?? 0;
      final weeklyActivity = Map<String, dynamic>.from(
        data['weeklyActivity'] ?? const {},
      );
      weeklyActivity[streakInfo.todayKey] =
          ((weeklyActivity[streakInfo.todayKey] as num?)?.toInt() ?? 0) +
          points;

      tx.set(progressRef, {
        'userId': uid,
        'completedLessons': completed,
        'totalPoints': newTotal,
        'weeklyPoints': oldWeekly + points,
        'currentStreak': streakInfo.streak,
        'longestStreak':
            streakInfo.streak > longest ? streakInfo.streak : longest,
        'lastActiveDate': streakInfo.todayKey,
        'lastOpenedLessonId': lessonId,
        'weeklyActivity': weeklyActivity,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      tx.set(txRef, {
        'userId': uid,
        'sourceType': 'lesson',
        'sourceId': lessonId,
        'points': points,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return (
        awarded: true,
        newTotalPoints: newTotal,
        newStreak: streakInfo.streak,
      );
    });
  }

  /// Saves a quiz attempt and awards points only for improvements over the
  /// user's previous best score for that category and difficulty.
  Future<({int pointsEarned, int newTotalPoints, int newBest})> saveQuizResult({
    required String uid,
    required String category,
    required String difficulty,
    required int score,
    required int totalQuestions,
  }) async {
    final progressRef = _db.collection(AppConstants.colUserProgress).doc(uid);
    final resultRef = _db.collection(AppConstants.colQuizResults).doc();
    final key = '${category}__$difficulty';

    return _db.runTransaction((tx) async {
      final snap = await tx.get(progressRef);
      final data = snap.data() ?? {};

      final bestMap = Map<String, dynamic>.from(
        data['bestQuizScores'] ?? const {},
      );
      final oldCategoryBest = (bestMap[key] as num?)?.toInt() ?? 0;
      final newCategoryBest = score > oldCategoryBest ? score : oldCategoryBest;
      final earnedPoints =
          (newCategoryBest - oldCategoryBest) *
          AppConstants.quizPointsPerCorrectImprovement;
      bestMap[key] = newCategoryBest;

      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      final oldWeekly = (data['weeklyPoints'] as num?)?.toInt() ?? 0;
      final oldHighest = (data['highestScore'] as num?)?.toInt() ?? 0;
      final oldTotalQuizzes = (data['totalQuizzes'] as num?)?.toInt() ?? 0;
      final oldScoreSum = (data['totalQuizScoreSum'] as num?)?.toInt() ?? 0;
      final newTotal = oldPoints + earnedPoints;
      final newHighest = score > oldHighest ? score : oldHighest;

      final streakInfo = OceanDateUtils.computeStreak(
        currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
        lastActiveDate: data['lastActiveDate'] as String? ?? '',
      );
      final longest = (data['longestStreak'] as num?)?.toInt() ?? 0;
      final weeklyActivity = Map<String, dynamic>.from(
        data['weeklyActivity'] ?? const {},
      );
      weeklyActivity[streakInfo.todayKey] =
          ((weeklyActivity[streakInfo.todayKey] as num?)?.toInt() ?? 0) +
          (earnedPoints > 0 ? earnedPoints : 1);

      tx.set(resultRef, {
        'userId': uid,
        'category': category,
        'difficulty': difficulty,
        'score': score,
        'totalQuestions': totalQuestions,
        'pointsEarned': earnedPoints,
        'completedAt': FieldValue.serverTimestamp(),
      });

      tx.set(progressRef, {
        'userId': uid,
        'bestQuizScores': bestMap,
        'totalPoints': newTotal,
        'weeklyPoints': oldWeekly + earnedPoints,
        'highestScore': newHighest,
        'latestScore': score,
        'totalQuizzes': oldTotalQuizzes + 1,
        'totalQuizScoreSum': oldScoreSum + score,
        'currentStreak': streakInfo.streak,
        'longestStreak':
            streakInfo.streak > longest ? streakInfo.streak : longest,
        'lastActiveDate': streakInfo.todayKey,
        'weeklyActivity': weeklyActivity,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (earnedPoints > 0) {
        tx.set(_db.collection(AppConstants.colRewardTransactions).doc(), {
          'userId': uid,
          'sourceType': 'quiz',
          'sourceId': resultRef.id,
          'points': earnedPoints,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return (
        pointsEarned: earnedPoints,
        newTotalPoints: newTotal,
        newBest: newCategoryBest,
      );
    });
  }

  Stream<List<QuizResultModel>> watchQuizHistory(String uid) {
    return _db
        .collection(AppConstants.colQuizResults)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => QuizResultModel.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
          return list;
        });
  }

  // ── Conservation Challenges & Submissions ───────────────────────────────

  Future<String> submitChallenge({
    required ChallengeModel challenge,
    required String userId,
    required String userName,
    required String photoUrl,
    required String reflection,
    required String status,
  }) async {
    final docRef = _db.collection(AppConstants.colChallengeSubmissions).doc();
    await docRef.set({
      'challengeId': challenge.id,
      'challengeTitle': challenge.title,
      'userId': userId,
      'userName': userName,
      'status': status,
      'photoUrl': photoUrl,
      'reflection': reflection.trim(),
      'adminFeedback': '',
      'rewardPoints': challenge.points,
      'submittedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future<void> updateChallengeSubmission({
    required String submissionId,
    required String status,
    String? photoUrl,
    String? reflection,
  }) async {
    final update = <String, dynamic>{
      'status': status,
      'submittedAt': FieldValue.serverTimestamp(),
    };
    if (photoUrl != null) update['photoUrl'] = photoUrl;
    if (reflection != null) update['reflection'] = reflection.trim();
    await _db
        .collection(AppConstants.colChallengeSubmissions)
        .doc(submissionId)
        .update(update);
  }

  Stream<List<ChallengeSubmissionModel>> watchUserSubmissions(String uid) {
    return _db
        .collection(AppConstants.colChallengeSubmissions)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => ChallengeSubmissionModel.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
          return list;
        });
  }

  // ── Eco Impact Tracker ──────────────────────────────────────────────────

  Future<void> addEcoImpact({
    required String userId,
    required String type,
    required double quantity,
    required String unit,
    String note = '',
  }) async {
    await _db.collection(AppConstants.colEcoImpact).add({
      'userId': userId,
      'type': type,
      'quantity': quantity,
      'unit': unit,
      'note': note.trim(),
      'verified': false, // Clearly marked self-reported
      'recordedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEcoImpact(String id) async {
    await _db.collection(AppConstants.colEcoImpact).doc(id).delete();
  }

  Stream<List<EcoImpactModel>> watchEcoImpact(String uid) {
    return _db
        .collection(AppConstants.colEcoImpact)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => EcoImpactModel.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
          return list;
        });
  }

  // ── Notifications & Achievements ────────────────────────────────────────

  Future<void> addNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
  }) async {
    await _db.collection(AppConstants.colNotifications).add({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<AppNotificationModel>> watchNotifications(String uid) {
    return _db
        .collection(AppConstants.colNotifications)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => AppNotificationModel.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> markNotificationRead(String id) async {
    await _db.collection(AppConstants.colNotifications).doc(id).update({
      'isRead': true,
    });
  }

  Future<void> markAllNotificationsRead(String uid) async {
    final snap =
        await _db
            .collection(AppConstants.colNotifications)
            .where('userId', isEqualTo: uid)
            .where('isRead', isEqualTo: false)
            .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> saveUnlockedAchievement({
    required String uid,
    required String badgeId,
  }) async {
    await _db
        .collection(AppConstants.colUserAchievements)
        .doc('${uid}_$badgeId')
        .set({
          'userId': uid,
          'badgeId': badgeId,
          'unlockedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  // ── Leaderboard (Public Profiles Only) ──────────────────────────────────

  Stream<List<PublicProfileModel>> watchLeaderboard({bool weekly = false}) {
    final field = weekly ? 'weeklyPoints' : 'totalPoints';
    return _db
        .collection(AppConstants.colPublicProfiles)
        .where('visible', isEqualTo: true)
        .orderBy(field, descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map((d) => PublicProfileModel.fromMap(d.data(), d.id))
                  .toList(),
        );
  }

  // ── Admin Dashboard & Content Management ────────────────────────────────

  Future<Map<String, int>> getAdminStats() async {
    final usersCount =
        await _db.collection(AppConstants.colUsers).count().get();
    final lessonsCount =
        await _db.collection(AppConstants.colLessons).count().get();
    final speciesCount =
        await _db.collection(AppConstants.colSpecies).count().get();
    final challengesCount =
        await _db.collection(AppConstants.colChallenges).count().get();
    final pendingCount =
        await _db
            .collection(AppConstants.colChallengeSubmissions)
            .where('status', isEqualTo: ChallengeStatus.pendingReview)
            .count()
            .get();

    return {
      'users': usersCount.count ?? 0,
      'lessons': lessonsCount.count ?? 0,
      'species': speciesCount.count ?? 0,
      'challenges': challengesCount.count ?? 0,
      'pending': pendingCount.count ?? 0,
    };
  }

  Stream<List<ChallengeSubmissionModel>> watchAllPendingSubmissions() {
    return _db
        .collection(AppConstants.colChallengeSubmissions)
        .where('status', isEqualTo: ChallengeStatus.pendingReview)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => ChallengeSubmissionModel.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
          return list;
        });
  }

  /// Admin approves or rejects a challenge submission.
  /// Points are awarded atomically ONCE upon approval.
  Future<void> reviewChallengeSubmission({
    required ChallengeSubmissionModel submission,
    required bool approve,
    required String feedback,
  }) async {
    final subRef = _db
        .collection(AppConstants.colChallengeSubmissions)
        .doc(submission.id);
    final progressRef = _db
        .collection(AppConstants.colUserProgress)
        .doc(submission.userId);
    final publicRef = _db
        .collection(AppConstants.colPublicProfiles)
        .doc(submission.userId);

    await _db.runTransaction((tx) async {
      final subSnap = await tx.get(subRef);
      if (!subSnap.exists) return;

      final currentStatus = subSnap.data()?['status'] as String? ?? '';
      if (currentStatus == ChallengeStatus.completed) return;

      if (!approve) {
        tx.update(subRef, {
          'status': ChallengeStatus.rejected,
          'adminFeedback': feedback.trim(),
          'reviewedAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      final progSnap = await tx.get(progressRef);
      final progData = progSnap.data() ?? {};
      final completed = List<String>.from(
        progData['completedActivities'] ?? const [],
      );
      final alreadyRewarded = completed.contains(submission.challengeId);
      final oldTotal = (progData['totalPoints'] as num?)?.toInt() ?? 0;
      final oldWeekly = (progData['weeklyPoints'] as num?)?.toInt() ?? 0;
      final pointsToAdd = alreadyRewarded ? 0 : submission.rewardPoints;
      final newTotal = oldTotal + pointsToAdd;

      if (!alreadyRewarded) {
        completed.add(submission.challengeId);
      }

      tx.update(subRef, {
        'status': ChallengeStatus.completed,
        'adminFeedback':
            feedback.trim().isEmpty
                ? 'Approved! Thank you for protecting our oceans.'
                : feedback.trim(),
        'reviewedAt': FieldValue.serverTimestamp(),
      });

      tx.set(progressRef, {
        'userId': submission.userId,
        'completedActivities': completed,
        'totalPoints': newTotal,
        'weeklyPoints': oldWeekly + pointsToAdd,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (pointsToAdd > 0) {
        tx.set(publicRef, {
          'totalPoints': newTotal,
          'weeklyPoints': oldWeekly + pointsToAdd,
          'level': UserLevelHelper.levelForPoints(newTotal),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    });

    await addNotification(
      userId: submission.userId,
      title: approve ? 'Challenge Approved! 🎉' : 'Challenge Needs Revision',
      body:
          approve
              ? 'Your "${submission.challengeTitle}" submission was approved! You earned +${submission.rewardPoints} pts.'
              : 'Your "${submission.challengeTitle}" submission was rejected. Feedback: $feedback',
      type: 'challenge',
    );
  }

  // Admin Content CRUD
  Future<void> upsertLesson(LessonModel lesson) async {
    await _db
        .collection(AppConstants.colLessons)
        .doc(lesson.id)
        .set(lesson.toMap());
  }

  Future<void> deleteLesson(String id) async {
    await _db.collection(AppConstants.colLessons).doc(id).delete();
  }

  Future<void> upsertSpecies(SpeciesModel species) async {
    await _db
        .collection(AppConstants.colSpecies)
        .doc(species.id)
        .set(species.toMap());
  }

  Future<void> deleteSpecies(String id) async {
    await _db.collection(AppConstants.colSpecies).doc(id).delete();
  }

  Future<void> upsertQuizQuestion(QuizQuestionModel question) async {
    await _db
        .collection(AppConstants.colQuizQuestions)
        .doc(question.id)
        .set(question.toMap());
  }

  Future<void> deleteQuizQuestion(String id) async {
    await _db.collection(AppConstants.colQuizQuestions).doc(id).delete();
  }

  Future<void> upsertChallenge(ChallengeModel challenge) async {
    await _db
        .collection(AppConstants.colChallenges)
        .doc(challenge.id)
        .set(challenge.toMap());
  }

  Future<void> deleteChallenge(String id) async {
    await _db.collection(AppConstants.colChallenges).doc(id).delete();
  }

  // ── Account Data Cleanup (Delete Account) ───────────────────────────────

  Future<void> deleteUserData(String uid) async {
    final batch = _db.batch();
    batch.delete(_db.collection(AppConstants.colUsers).doc(uid));
    batch.delete(_db.collection(AppConstants.colPublicProfiles).doc(uid));
    batch.delete(_db.collection(AppConstants.colUserProgress).doc(uid));
    await batch.commit();

    for (final col in [
      AppConstants.colQuizResults,
      AppConstants.colChallengeSubmissions,
      AppConstants.colEcoImpact,
      AppConstants.colNotifications,
      AppConstants.colUserBookmarks,
      AppConstants.colUserAchievements,
    ]) {
      final snap =
          await _db
              .collection(col)
              .where('userId', isEqualTo: uid)
              .limit(400)
              .get();
      if (snap.docs.isEmpty) continue;
      final subBatch = _db.batch();
      for (final d in snap.docs) {
        subBatch.delete(d.reference);
      }
      await subBatch.commit();
    }
  }
}
