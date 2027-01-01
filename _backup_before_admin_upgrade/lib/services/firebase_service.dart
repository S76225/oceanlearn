import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/app_theme.dart';
import '../core/sample_data.dart';
import '../models/ocean_models.dart';

/// Simple Firebase helper wrapping Authentication and Cloud Firestore CRUD.
/// Uses lazy getters so tests or offline launches never crash before init.
class FirebaseService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── AUTHENTICATION (Email & Password only) ───────────────────────────────

  Future<UserCredential> register(
    String name,
    String email,
    String password,
  ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());

    // CREATE: Save initial user profile and empty progress documents
    final batch = _db.batch();
    batch.set(_db.collection(AppConstants.usersCollection).doc(user.uid), {
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_db.collection(AppConstants.progressCollection).doc(user.uid), {
      'userId': user.uid,
      'completedLessons': <String>[],
      'completedActivities': <String>[],
      'lastLessonId': '',
      'totalPoints': 0,
      'highestScore': 0,
      'totalQuizzes': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return cred;
  }

  Future<UserCredential> login(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() => _auth.signOut();

  // ── READ & UPDATE USER PROFILE ───────────────────────────────────────────

  Future<Map<String, dynamic>> getUserProfile(String uid) async {
    final doc =
        await _db.collection(AppConstants.usersCollection).doc(uid).get();
    return doc.data() ?? {};
  }

  Future<void> updateUserName(String uid, String newName) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).set({
      'uid': uid,
      'name': newName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(newName.trim());
  }

  // ── READ EDUCATIONAL CONTENT (with bundled sample fallback) ──────────────

  Future<List<Lesson>> fetchLessons() async {
    final snap = await _db.collection(AppConstants.lessonsCollection).get();
    if (snap.docs.isEmpty) return List.from(sampleLessons);
    return snap.docs.map((d) => Lesson.fromMap(d.data(), d.id)).toList();
  }

  Future<List<Species>> fetchSpecies() async {
    final snap = await _db.collection(AppConstants.speciesCollection).get();
    if (snap.docs.isEmpty) return List.from(sampleSpecies);
    return snap.docs.map((d) => Species.fromMap(d.data(), d.id)).toList();
  }

  Future<List<QuizQuestion>> fetchQuizQuestions() async {
    final snap = await _db.collection(AppConstants.quizCollection).get();
    if (snap.docs.isEmpty) return List.from(sampleQuizQuestions);
    return snap.docs.map((d) => QuizQuestion.fromMap(d.data(), d.id)).toList();
  }

  Future<List<ConservationActivity>> fetchActivities() async {
    final snap = await _db.collection(AppConstants.activitiesCollection).get();
    if (snap.docs.isEmpty) return List.from(sampleActivities);
    return snap.docs
        .map((d) => ConservationActivity.fromMap(d.data(), d.id))
        .toList();
  }

  // ── READ USER PROGRESS ───────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUserProgress(String uid) async {
    final doc =
        await _db.collection(AppConstants.progressCollection).doc(uid).get();
    return doc.data() ?? {};
  }

  Future<void> saveLastLesson(String uid, String lessonId) async {
    await _db.collection(AppConstants.progressCollection).doc(uid).set({
      'userId': uid,
      'lastLessonId': lessonId,
    }, SetOptions(merge: true));
  }

  // ── UPDATE: COMPLETE LESSON / ACTIVITY (transaction prevents duplicates) ─

  Future<bool> completeItem({
    required String uid,
    required String fieldName, // 'completedLessons' or 'completedActivities'
    required String itemId,
    required int points,
  }) async {
    final ref = _db.collection(AppConstants.progressCollection).doc(uid);
    return _db.runTransaction<bool>((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};
      final list = List<String>.from(data[fieldName] ?? const []);

      // Do not award duplicate points if already completed
      if (list.contains(itemId)) return false;

      list.add(itemId);
      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      tx.set(ref, {
        'userId': uid,
        fieldName: list,
        'totalPoints': oldPoints + points,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    });
  }

  // ── CREATE / READ / DELETE QUIZ RESULTS ──────────────────────────────────

  /// Saves quiz score and awards +5 points for each improvement over highest score.
  Future<int> saveQuizResult({
    required String uid,
    required int score,
    required int totalQuestions,
  }) async {
    final progressRef = _db
        .collection(AppConstants.progressCollection)
        .doc(uid);
    final resultRef = _db.collection(AppConstants.quizResultsCollection).doc();

    return _db.runTransaction<int>((tx) async {
      final snap = await tx.get(progressRef);
      final data = snap.data() ?? {};

      final oldHigh = (data['highestScore'] as num?)?.toInt() ?? 0;
      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      final oldAttempts = (data['totalQuizzes'] as num?)?.toInt() ?? 0;

      final newHigh = score > oldHigh ? score : oldHigh;
      final earnedPoints = (newHigh - oldHigh) * 5;

      // CREATE: save attempt document
      tx.set(resultRef, {
        'userId': uid,
        'score': score,
        'totalQuestions': totalQuestions,
        'pointsEarned': earnedPoints,
        'completedAt': FieldValue.serverTimestamp(),
      });

      // UPDATE: update progress summary
      tx.set(progressRef, {
        'userId': uid,
        'highestScore': newHigh,
        'totalQuizzes': oldAttempts + 1,
        'totalPoints': oldPoints + earnedPoints,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return earnedPoints;
    });
  }

  Future<List<QuizResult>> getQuizHistory(String uid) async {
    final snap =
        await _db
            .collection(AppConstants.quizResultsCollection)
            .where('userId', isEqualTo: uid)
            .get();
    final list =
        snap.docs.map((d) => QuizResult.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return list;
  }

  // DELETE: remove a single quiz history record
  Future<void> deleteQuizResult(String resultId) async {
    await _db
        .collection(AppConstants.quizResultsCollection)
        .doc(resultId)
        .delete();
  }

  // ── CREATE / READ / DELETE FAVOURITE SPECIES ─────────────────────────────

  Future<List<String>> getFavouriteSpecies(String uid) async {
    final snap =
        await _db
            .collection(AppConstants.favouritesCollection)
            .where('userId', isEqualTo: uid)
            .get();
    return snap.docs
        .map((d) => d.data()['speciesId'] as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toList();
  }

  Future<void> addFavouriteSpecies(String uid, String speciesId) async {
    await _db
        .collection(AppConstants.favouritesCollection)
        .doc('${uid}_$speciesId')
        .set({
          'userId': uid,
          'speciesId': speciesId,
          'addedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> removeFavouriteSpecies(String uid, String speciesId) async {
    await _db
        .collection(AppConstants.favouritesCollection)
        .doc('${uid}_$speciesId')
        .delete();
  }

  /// Maps Firebase Auth error codes to simple, friendly messages.
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'network-request-failed':
          return 'Please check your internet connection.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
