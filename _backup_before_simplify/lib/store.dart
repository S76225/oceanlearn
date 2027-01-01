import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'content.dart';

// ==========================================
// OCEANLEARN STORE
// ==========================================

class OceanStore extends ChangeNotifier {
  // ==========================================
  // FIREBASE
  // ==========================================

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================
  // USER INFORMATION
  // ==========================================

  User? get currentUser => _auth.currentUser;

  String userName = '';
  String userEmail = '';

  bool isLoading = false;

  String errorMessage = '';

  bool get isLoggedIn => currentUser != null;

  // ==========================================
  // USER PROGRESS
  // ==========================================

  List<String> completedLessons = [];

  List<String> completedActivities = [];

  int totalPoints = 0;

  int highestScore = 0;

  int latestScore = 0;

  int totalQuizzes = 0;

  // ==========================================
  // PROFILE INITIALIZATION
  // ==========================================

  Future<void> initializeUser() async {
    if (currentUser != null) {
      await loadUserData();
    }
  }

  // ==========================================
  // LOADING STATE
  // ==========================================

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // ==========================================
  // REGISTER USER
  // ==========================================

  Future<bool> registerUser(String name, String email, String password) async {
    if (isLoading) return false;

    setLoading(true);

    errorMessage = '';

    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      String uid = credential.user!.uid;

      WriteBatch batch = _firestore.batch();

      batch.set(_firestore.collection('users').doc(uid), {
        'uid': uid,
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.set(_firestore.collection('user_progress').doc(uid), {
        'userId': uid,
        'completedLessons': [],
        'completedActivities': [],
        'totalPoints': 0,
        'highestScore': 0,
        'latestScore': 0,
        'totalQuizzes': 0,
      });

      await batch.commit();

      userName = name.trim();
      userEmail = email.trim();

      completedLessons = [];
      completedActivities = [];

      totalPoints = 0;
      highestScore = 0;
      latestScore = 0;
      totalQuizzes = 0;

      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        errorMessage = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Please enter a valid email.';
      } else {
        errorMessage = e.message ?? 'Registration failed.';
      }

      return false;
    } catch (e) {
      errorMessage = 'Unable to save your profile. Please check Firebase.';

      if (currentUser != null) {
        await _auth.signOut();
      }

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // LOGIN USER
  // ==========================================

  Future<bool> loginUser(String email, String password) async {
    if (isLoading) return false;

    setLoading(true);

    errorMessage = '';

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await loadUserData();

      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        errorMessage = 'Account not found.';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = 'Incorrect email or password.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email address.';
      } else if (e.code == 'too-many-requests') {
        errorMessage = 'Too many attempts. Try again later.';
      } else {
        errorMessage = e.message ?? 'Login failed.';
      }

      return false;
    } catch (e) {
      errorMessage = 'Unable to load your account.';

      if (currentUser != null) {
        await _auth.signOut();
      }

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // LOAD USER DATA - READ
  // ==========================================

  Future<void> loadUserData() async {
    if (currentUser == null) return;

    String uid = currentUser!.uid;

    final userDoc = await _firestore.collection('users').doc(uid).get();

    final progressDoc =
        await _firestore.collection('user_progress').doc(uid).get();

    final userData = userDoc.data() ?? {};

    final progressData = progressDoc.data() ?? {};

    userName = userData['name'] ?? currentUser!.displayName ?? 'Ocean Explorer';

    userEmail = userData['email'] ?? currentUser!.email ?? '';

    completedLessons = List<String>.from(
      progressData['completedLessons'] ?? [],
    );

    completedActivities = List<String>.from(
      progressData['completedActivities'] ?? [],
    );

    totalPoints = progressData['totalPoints'] ?? 0;

    highestScore = progressData['highestScore'] ?? 0;

    latestScore = progressData['latestScore'] ?? 0;

    totalQuizzes = progressData['totalQuizzes'] ?? 0;

    notifyListeners();
  }

  // ==========================================
  // UPDATE PROFILE
  // ==========================================

  Future<bool> updateProfile(String newName) async {
    if (currentUser == null || isLoading) {
      return false;
    }

    if (newName.trim().isEmpty) {
      errorMessage = 'Name cannot be empty.';
      notifyListeners();
      return false;
    }

    setLoading(true);

    errorMessage = '';

    try {
      await _firestore.collection('users').doc(currentUser!.uid).set({
        'name': newName.trim(),
        'email': currentUser!.email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      userName = newName.trim();

      return true;
    } catch (e) {
      errorMessage = 'Unable to update profile.';

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // FORGOT PASSWORD
  // ==========================================

  Future<bool> resetPassword(String email) async {
    if (isLoading) return false;

    setLoading(true);

    errorMessage = '';

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? 'Unable to send reset email.';

      return false;
    } catch (e) {
      errorMessage = 'Something went wrong.';

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // CHECK COMPLETED LESSON
  // ==========================================

  bool isLessonCompleted(String lessonId) {
    return completedLessons.contains(lessonId);
  }

  // ==========================================
  // CHECK COMPLETED ACTIVITY
  // ==========================================

  bool isActivityCompleted(String activityId) {
    return completedActivities.contains(activityId);
  }

  // ==========================================
  // COMPLETE LESSON
  // ==========================================

  Future<bool> completeLesson(String lessonId) async {
    final index = lessons.indexWhere((lesson) => lesson['id'] == lessonId);

    if (index == -1) return false;

    return _completeItem(
      field: 'completedLessons',
      itemId: lessonId,
      points: lessons[index]['points'] as int,
    );
  }

  // ==========================================
  // COMPLETE CONSERVATION ACTIVITY
  // ==========================================

  Future<bool> completeActivity(String activityId) async {
    final index = activities.indexWhere(
      (activity) => activity['id'] == activityId,
    );

    if (index == -1) return false;

    return _completeItem(
      field: 'completedActivities',
      itemId: activityId,
      points: activities[index]['points'] as int,
    );
  }

  // ==========================================
  // SAVE COMPLETION AND POINTS
  // ==========================================

  Future<bool> _completeItem({
    required String field,
    required String itemId,
    required int points,
  }) async {
    if (currentUser == null || isLoading) {
      return false;
    }

    setLoading(true);

    errorMessage = '';

    try {
      final reference = _firestore
          .collection('user_progress')
          .doc(currentUser!.uid);

      final uid = currentUser!.uid;

      final success = await _firestore.runTransaction<bool>((
        transaction,
      ) async {
        final snapshot = await transaction.get(reference);

        final data = snapshot.data() ?? {};

        final items = List<String>.from(data[field] ?? []);

        if (items.contains(itemId)) {
          return false;
        }

        items.add(itemId);

        final int existingPoints = data['totalPoints'] ?? 0;

        transaction.set(reference, {
          'userId': uid,
          field: items,
          'totalPoints': existingPoints + points,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        return true;
      });

      await loadUserData();

      if (!success) {
        errorMessage = 'Already completed.';
      }

      return success;
    } catch (e) {
      errorMessage = 'Unable to save your progress.';

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // SAVE QUIZ RESULT - CREATE
  // ==========================================

  Future<bool> saveQuizResult(int score) async {
    if (currentUser == null || isLoading) {
      return false;
    }

    if (score < 0 || score > quizQuestions.length) {
      return false;
    }

    setLoading(true);

    errorMessage = '';

    try {
      final uid = currentUser!.uid;

      final progressRef = _firestore.collection('user_progress').doc(uid);

      final resultRef = _firestore.collection('quiz_results').doc();

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(progressRef);

        final data = snapshot.data() ?? {};

        final int oldHighest = data['highestScore'] ?? 0;

        final int oldPoints = data['totalPoints'] ?? 0;

        final int oldAttempts = data['totalQuizzes'] ?? 0;

        final int newHighest = score > oldHighest ? score : oldHighest;

        // 5 points for each improvement in best score.

        final int earnedPoints = (newHighest - oldHighest) * 5;

        transaction.set(resultRef, {
          'userId': uid,
          'score': score,
          'totalQuestions': quizQuestions.length,
          'pointsEarned': earnedPoints,
          'completedAt': FieldValue.serverTimestamp(),
        });

        transaction.set(progressRef, {
          'userId': uid,
          'highestScore': newHighest,
          'latestScore': score,
          'totalQuizzes': oldAttempts + 1,
          'totalPoints': oldPoints + earnedPoints,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

      await loadUserData();

      return true;
    } catch (e) {
      errorMessage = 'Unable to save quiz result.';

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // QUIZ HISTORY
  // ==========================================

  Stream<QuerySnapshot<Map<String, dynamic>>> getQuizHistory() {
    final user = currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('quiz_results')
        .where('userId', isEqualTo: user.uid)
        .snapshots();
  }

  // ==========================================
  // LEARNING PROGRESS
  // ==========================================

  double get lessonProgress {
    if (lessons.isEmpty) return 0;

    return (completedLessons.length / lessons.length)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // ==========================================
  // ACTIVITY PROGRESS
  // ==========================================

  double get activityProgress {
    if (activities.isEmpty) return 0;

    return (completedActivities.length / activities.length)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // ==========================================
  // OVERALL PROGRESS
  // ==========================================

  double get overallProgress {
    final totalItems = lessons.length + activities.length;

    if (totalItems == 0) return 0;

    final completedItems = completedLessons.length + completedActivities.length;

    return (completedItems / totalItems).clamp(0.0, 1.0).toDouble();
  }

  // ==========================================
  // PROGRESS PERCENTAGE
  // ==========================================

  int get progressPercentage {
    return (overallProgress * 100).round();
  }

  // ==========================================
  // QUIZ PERCENTAGE
  // ==========================================

  int get quizPercentage {
    if (quizQuestions.isEmpty) return 0;

    return (highestScore / quizQuestions.length * 100).round();
  }

  // ==========================================
  // ACHIEVEMENTS
  // ==========================================

  List<Map<String, dynamic>> get unlockedAchievements {
    return achievements
        .where((achievement) => totalPoints >= achievement['requiredPoints'])
        .toList();
  }

  // ==========================================
  // CHECK ACHIEVEMENT
  // ==========================================

  bool isAchievementUnlocked(int requiredPoints) {
    return totalPoints >= requiredPoints;
  }

  // ==========================================
  // USER LEVEL
  // ==========================================

  String get userLevel {
    if (totalPoints >= 200) {
      return 'Ocean Master';
    }

    if (totalPoints >= 150) {
      return 'Ocean Hero';
    }

    if (totalPoints >= 100) {
      return 'Marine Guardian';
    }

    if (totalPoints >= 50) {
      return 'Ocean Explorer';
    }

    if (totalPoints >= 10) {
      return 'First Diver';
    }

    return 'Beginner';
  }

  // ==========================================
  // RESET PROGRESS - DELETE
  // ==========================================

  Future<bool> resetProgress() async {
    if (currentUser == null || isLoading) {
      return false;
    }

    setLoading(true);

    errorMessage = '';

    try {
      final uid = currentUser!.uid;

      final progressRef = _firestore.collection('user_progress').doc(uid);

      // Delete quiz history in smaller batches.

      while (true) {
        final history = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: uid)
            .limit(400)
            .get(const GetOptions(source: Source.server));

        if (history.docs.isEmpty) break;

        final batch = _firestore.batch();

        for (final document in history.docs) {
          batch.delete(document.reference);
        }

        await batch.commit();
      }

      await progressRef.delete();

      completedLessons.clear();
      completedActivities.clear();

      totalPoints = 0;
      highestScore = 0;
      latestScore = 0;
      totalQuizzes = 0;

      return true;
    } catch (e) {
      errorMessage = 'Unable to reset progress.';

      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==========================================
  // LOGOUT USER
  // ==========================================

  Future<void> logoutUser() async {
    if (isLoading) return;

    await _auth.signOut();

    userName = '';
    userEmail = '';

    completedLessons = [];
    completedActivities = [];

    totalPoints = 0;
    highestScore = 0;
    latestScore = 0;
    totalQuizzes = 0;

    errorMessage = '';

    notifyListeners();
  }

  // ==========================================
  // CLEAR ERROR
  // ==========================================

  void clearError() {
    errorMessage = '';
    notifyListeners();
  }
}
