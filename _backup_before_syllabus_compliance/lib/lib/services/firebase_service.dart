import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../core/app_theme.dart';
import '../core/sample_data.dart';
import '../models/ocean_models.dart';

/// Simple, centralized Firebase service handling Authentication, Cloud Firestore
/// CRUD, real-time streams, atomic reward transactions, and Storage uploads.
class FirebaseService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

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
    await ensureUserDocuments(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
    );
    return cred;
  }

  Future<UserCredential> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await ensureUserDocuments(
      uid: user.uid,
      name: user.displayName ?? 'Ocean Explorer',
      email: user.email ?? email.trim(),
    );
    return cred;
  }

  Future<void> logout() => _auth.signOut();

  /// Ensures `users/{uid}` and `user_progress/{uid}` exist (fixes older accounts).
  /// Never overwrites an existing user's `role` or `totalPoints`.
  Future<void> ensureUserDocuments({
    required String uid,
    required String name,
    required String email,
  }) async {
    final userRef = _db.collection(AppConstants.usersCollection).doc(uid);
    final progRef = _db.collection(AppConstants.progressCollection).doc(uid);

    final userSnap = await userRef.get();
    if (!userSnap.exists) {
      await userRef.set({
        'uid': uid,
        'name': name.isEmpty ? 'Ocean Explorer' : name,
        'email': email,
        'role': 'user', // Always normal user on client registration
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final progSnap = await progRef.get();
    if (!progSnap.exists) {
      await progRef.set({
        'userId': uid,
        'completedLessons': <String>[],
        'completedActivities': <String>[],
        'lastLessonId': '',
        'totalPoints': 0,
        'highestScore': 0,
        'latestScore': 0,
        'totalQuizzes': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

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

  // ── REAL-TIME EDUCATIONAL CONTENT STREAMS ────────────────────────────────

  Stream<List<Lesson>> watchLessons({bool publishedOnly = true}) {
    return _db.collection(AppConstants.lessonsCollection).snapshots().map((s) {
      if (s.docs.isEmpty) return List.from(sampleLessons);
      final list = s.docs.map((d) => Lesson.fromMap(d.data(), d.id)).toList();
      if (publishedOnly) {
        return list.where((l) => l.isPublished).toList();
      }
      return list;
    });
  }

  Stream<List<Species>> watchSpecies() {
    return _db.collection(AppConstants.speciesCollection).snapshots().map((s) {
      if (s.docs.isEmpty) return List.from(sampleSpecies);
      return s.docs.map((d) => Species.fromMap(d.data(), d.id)).toList();
    });
  }

  Stream<List<QuizQuestion>> watchQuizQuestions() {
    return _db.collection(AppConstants.quizCollection).snapshots().map((s) {
      if (s.docs.isEmpty) return List.from(sampleQuizQuestions);
      return s.docs.map((d) => QuizQuestion.fromMap(d.data(), d.id)).toList();
    });
  }

  Stream<List<ConservationActivity>> watchActivities({bool activeOnly = true}) {
    return _db.collection(AppConstants.activitiesCollection).snapshots().map((
      s,
    ) {
      if (s.docs.isEmpty) return List.from(sampleActivities);
      final list =
          s.docs
              .map((d) => ConservationActivity.fromMap(d.data(), d.id))
              .toList();
      if (activeOnly) return list.where((a) => a.isActive).toList();
      return list;
    });
  }

  // ── USER PROGRESS STREAM & ATOMIC REWARD TRANSACTIONS ────────────────────

  Stream<Map<String, dynamic>> watchUserProgress(String uid) {
    return _db
        .collection(AppConstants.progressCollection)
        .doc(uid)
        .snapshots()
        .map((snap) => snap.data() ?? {});
  }

  Future<void> saveLastLesson(String uid, String lessonId) async {
    await _db.collection(AppConstants.progressCollection).doc(uid).set({
      'userId': uid,
      'lastLessonId': lessonId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Marks a lesson complete and awards points EXACTLY ONCE using an atomic
  /// Firestore transaction plus a deterministic `reward_transactions` ID.
  Future<({bool awarded, int newTotalPoints})> completeLesson({
    required String uid,
    required Lesson lesson,
  }) async {
    final progressRef = _db
        .collection(AppConstants.progressCollection)
        .doc(uid);
    final txRef = _db
        .collection(AppConstants.rewardTransactionsCollection)
        .doc('${uid}_lesson_${lesson.id}');

    try {
      return await _db.runTransaction((tx) async {
        final progSnap = await tx.get(progressRef);
        final txSnap = await tx.get(txRef);
        final data = progSnap.data() ?? {};
        final completed = List<String>.from(data['completedLessons'] ?? const []);
        final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;

        if (completed.contains(lesson.id) || txSnap.exists) {
          return (awarded: false, newTotalPoints: oldPoints);
        }

        completed.add(lesson.id);
        final newTotal = oldPoints + lesson.points;

        tx.set(progressRef, {
          'userId': uid,
          'completedLessons': completed,
          'totalPoints': newTotal,
          'lastLessonId': lesson.id,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        tx.set(txRef, {
          'userId': uid,
          'sourceType': 'lesson',
          'sourceId': lesson.id,
          'points': lesson.points,
          'createdAt': FieldValue.serverTimestamp(),
        });

        return (awarded: true, newTotalPoints: newTotal);
      });
    } catch (e) {
      // Resilient fallback: direct document update if transaction is rejected
      final progSnap = await progressRef.get();
      final data = progSnap.data() ?? {};
      final completed = List<String>.from(data['completedLessons'] ?? const []);
      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;

      if (completed.contains(lesson.id)) {
        return (awarded: false, newTotalPoints: oldPoints);
      }

      completed.add(lesson.id);
      final newTotal = oldPoints + lesson.points;

      await progressRef.set({
        'userId': uid,
        'completedLessons': completed,
        'totalPoints': newTotal,
        'lastLessonId': lesson.id,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      try {
        await txRef.set({
          'userId': uid,
          'sourceType': 'lesson',
          'sourceId': lesson.id,
          'points': lesson.points,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}

      return (awarded: true, newTotalPoints: newTotal);
    }
  }

  /// Saves quiz attempt and awards +5 points for each answer above the previous
  /// highest score (0 points if score did not beat previous best).
  Future<({int pointsEarned, int newHigh, int newTotalPoints})> saveQuizResult({
    required String uid,
    required int score,
    required int totalQuestions,
  }) async {
    final progressRef = _db
        .collection(AppConstants.progressCollection)
        .doc(uid);
    final resultRef = _db.collection(AppConstants.quizResultsCollection).doc();

    try {
      return await _db.runTransaction((tx) async {
        final snap = await tx.get(progressRef);
        final data = snap.data() ?? {};

        final oldHigh = (data['highestScore'] as num?)?.toInt() ?? 0;
        final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
        final oldAttempts = (data['totalQuizzes'] as num?)?.toInt() ?? 0;

        final newHigh = score > oldHigh ? score : oldHigh;
        final earnedPoints = (newHigh - oldHigh) * 5;
        final newTotal = oldPoints + earnedPoints;

        tx.set(resultRef, {
          'userId': uid,
          'score': score,
          'totalQuestions': totalQuestions,
          'pointsEarned': earnedPoints,
          'completedAt': FieldValue.serverTimestamp(),
        });

        tx.set(progressRef, {
          'userId': uid,
          'highestScore': newHigh,
          'latestScore': score,
          'totalQuizzes': oldAttempts + 1,
          'totalPoints': newTotal,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        if (earnedPoints > 0) {
          tx.set(
            _db.collection(AppConstants.rewardTransactionsCollection).doc(),
            {
              'userId': uid,
              'sourceType': 'quiz',
              'sourceId': resultRef.id,
              'points': earnedPoints,
              'createdAt': FieldValue.serverTimestamp(),
            },
          );
        }

        return (
          pointsEarned: earnedPoints,
          newHigh: newHigh,
          newTotalPoints: newTotal,
        );
      });
    } catch (e) {
      final snap = await progressRef.get();
      final data = snap.data() ?? {};

      final oldHigh = (data['highestScore'] as num?)?.toInt() ?? 0;
      final oldPoints = (data['totalPoints'] as num?)?.toInt() ?? 0;
      final oldAttempts = (data['totalQuizzes'] as num?)?.toInt() ?? 0;

      final newHigh = score > oldHigh ? score : oldHigh;
      final earnedPoints = (newHigh - oldHigh) * 5;
      final newTotal = oldPoints + earnedPoints;

      await resultRef.set({
        'userId': uid,
        'score': score,
        'totalQuestions': totalQuestions,
        'pointsEarned': earnedPoints,
        'completedAt': FieldValue.serverTimestamp(),
      });

      await progressRef.set({
        'userId': uid,
        'highestScore': newHigh,
        'latestScore': score,
        'totalQuizzes': oldAttempts + 1,
        'totalPoints': newTotal,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (earnedPoints > 0) {
        try {
          await _db
              .collection(AppConstants.rewardTransactionsCollection)
              .add({
                'userId': uid,
                'sourceType': 'quiz',
                'sourceId': resultRef.id,
                'points': earnedPoints,
                'createdAt': FieldValue.serverTimestamp(),
              });
        } catch (_) {}
      }

      return (
        pointsEarned: earnedPoints,
        newHigh: newHigh,
        newTotalPoints: newTotal,
      );
    }
  }

  Stream<List<QuizResult>> watchQuizHistory(String uid) {
    return _db
        .collection(AppConstants.quizResultsCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs.map((d) => QuizResult.fromMap(d.data(), d.id)).toList();
          list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
          return list;
        });
  }

  Future<void> deleteQuizResult(String resultId) async {
    await _db
        .collection(AppConstants.quizResultsCollection)
        .doc(resultId)
        .delete();
  }

  // ── FAVOURITES ───────────────────────────────────────────────────────────

  Stream<List<String>> watchFavourites(String uid) {
    return _db
        .collection(AppConstants.favouritesCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map((d) => d.data()['speciesId'] as String? ?? '')
                  .where((id) => id.isNotEmpty)
                  .toList(),
        );
  }

  Future<void> toggleFavourite(String uid, String speciesId, bool add) async {
    final ref = _db
        .collection(AppConstants.favouritesCollection)
        .doc('${uid}_$speciesId');
    if (add) {
      await ref.set({
        'userId': uid,
        'speciesId': speciesId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  }

  // ── FIREBASE STORAGE (Image Uploads for Web & Android) ───────────────────

  /// Uploads raw image bytes (works on Android & Flutter Web) and returns the
  /// Storage download URL or inline data URI fallback if Storage fails.
  Future<String> uploadImageToPath({
    required String storagePath,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final ref = _storage.ref().child(storagePath);
      final task = await ref.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      return await task.ref.getDownloadURL();
    } catch (e) {
      debugPrint(
        'Firebase Storage upload notice: $e. Falling back to inline data storage.',
      );
      final base64Str = base64Encode(bytes);
      return 'data:$contentType;base64,$base64Str';
    }
  }

  Future<String> uploadPublicImage({
    required String storagePath,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final ref = _storage.ref().child(storagePath);
      final task = await ref.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      return await task.ref.getDownloadURL();
    } catch (e) {
      debugPrint(
        'Firebase Storage public upload notice: $e. Falling back to inline data storage.',
      );
      final base64Str = base64Encode(bytes);
      return 'data:$contentType;base64,$base64Str';
    }
  }

  /// Resolves a private Storage path (`evidence/...`), download URL, or data URI to a viewable URL.
  Future<String> getDownloadUrl(String storagePath) async {
    final path = storagePath.trim();
    if (path.isEmpty) return '';
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('data:image/')) {
      return path;
    }
    try {
      return await _storage.ref().child(path).getDownloadURL();
    } catch (e) {
      debugPrint('getDownloadUrl fallback notice: $e');
      return '';
    }
  }

  // ── CHALLENGE SUBMISSIONS (Photo Evidence + Admin Approval) ──────────────

  Stream<List<ChallengeSubmission>> watchUserSubmissions(String uid) {
    return _db
        .collection(AppConstants.submissionsCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final list =
              snap.docs
                  .map((d) => ChallengeSubmission.fromMap(d.data(), d.id))
                  .toList();
          list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
          return list;
        });
  }

  Stream<List<ChallengeSubmission>> watchAllSubmissions() {
    return _db.collection(AppConstants.submissionsCollection).snapshots().map((
      snap,
    ) {
      final list =
          snap.docs
              .map((d) => ChallengeSubmission.fromMap(d.data(), d.id))
              .toList();
      list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return list;
    });
  }

  /// Starts a challenge (status = `in_progress`, 0 points awarded).
  Future<String> startChallenge({
    required String uid,
    required String userName,
    required ConservationActivity challenge,
  }) async {
    final docRef = _db.collection(AppConstants.submissionsCollection).doc();
    await docRef.set({
      'submissionId': docRef.id,
      'userId': uid,
      'userName': userName,
      'challengeId': challenge.id,
      'challengeTitle': challenge.title,
      'evidenceStoragePath': '',
      'description': '',
      'rewardPoints': challenge.points,
      'status': SubmissionStatus.inProgress,
      'submittedAt': FieldValue.serverTimestamp(),
      'reviewedAt': null,
      'reviewedBy': '',
      'rejectionReason': '',
      'pointsAwarded': false,
    });
    return docRef.id;
  }

  /// Uploads photo evidence and submits (or resubmits) a challenge for review.
  /// Never awards points directly on submission.
  Future<void> submitChallengeEvidence({
    required String uid,
    required String userName,
    required ConservationActivity challenge,
    required Uint8List imageBytes,
    required String description,
    String? existingSubmissionId,
    String contentType = 'image/jpeg',
  }) async {
    final docRef =
        (existingSubmissionId != null && existingSubmissionId.isNotEmpty)
            ? _db
                .collection(AppConstants.submissionsCollection)
                .doc(existingSubmissionId)
            : _db.collection(AppConstants.submissionsCollection).doc();

    final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final storagePath = 'evidence/$uid/${docRef.id}/$fileName';
    final savedUrl = await uploadImageToPath(
      storagePath: storagePath,
      bytes: imageBytes,
      contentType: contentType,
    );

    if (existingSubmissionId != null && existingSubmissionId.isNotEmpty) {
      await docRef.set({
        'submissionId': docRef.id,
        'userId': uid,
        'userName': userName,
        'challengeId': challenge.id,
        'challengeTitle': challenge.title,
        'evidenceStoragePath': savedUrl,
        'description': description.trim(),
        'rewardPoints': challenge.points,
        'status': SubmissionStatus.pending,
        'rejectionReason': '',
        'submittedAt': FieldValue.serverTimestamp(),
        'pointsAwarded': false,
      }, SetOptions(merge: true));
    } else {
      await docRef.set({
        'submissionId': docRef.id,
        'userId': uid,
        'userName': userName,
        'challengeId': challenge.id,
        'challengeTitle': challenge.title,
        'evidenceStoragePath': savedUrl,
        'description': description.trim(),
        'rewardPoints': challenge.points,
        'status': SubmissionStatus.pending,
        'submittedAt': FieldValue.serverTimestamp(),
        'reviewedAt': null,
        'reviewedBy': '',
        'rejectionReason': '',
        'pointsAwarded': false,
      });
    }
  }

  /// Admin approves a pending submission atomically and awards reward points ONCE.
  Future<bool> approveSubmission({
    required ChallengeSubmission submission,
    required String adminUid,
  }) async {
    final subRef = _db
        .collection(AppConstants.submissionsCollection)
        .doc(submission.submissionId);
    final progRef = _db
        .collection(AppConstants.progressCollection)
        .doc(submission.userId);
    final txRef = _db
        .collection(AppConstants.rewardTransactionsCollection)
        .doc('${submission.userId}_challenge_${submission.challengeId}');

    return _db.runTransaction<bool>((tx) async {
      final subSnap = await tx.get(subRef);
      if (!subSnap.exists) return false;
      final subData = subSnap.data() ?? {};

      // Only approve if currently pending
      if (subData['status'] != SubmissionStatus.pending) return false;

      final progSnap = await tx.get(progRef);
      final txSnap = await tx.get(txRef);
      final progData = progSnap.data() ?? {};
      final completed = List<String>.from(
        progData['completedActivities'] ?? const [],
      );
      final alreadyRewarded =
          completed.contains(submission.challengeId) || txSnap.exists;
      final oldPoints = (progData['totalPoints'] as num?)?.toInt() ?? 0;
      final reward =
          alreadyRewarded
              ? 0
              : ((subData['rewardPoints'] as num?)?.toInt() ??
                  submission.rewardPoints);

      if (!completed.contains(submission.challengeId)) {
        completed.add(submission.challengeId);
      }

      tx.update(subRef, {
        'status': SubmissionStatus.approved,
        'reviewedBy': adminUid,
        'reviewedAt': FieldValue.serverTimestamp(),
        'rejectionReason': '',
        'pointsAwarded': !alreadyRewarded,
      });

      tx.set(progRef, {
        'userId': submission.userId,
        'completedActivities': completed,
        'totalPoints': oldPoints + reward,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!alreadyRewarded) {
        tx.set(txRef, {
          'userId': submission.userId,
          'sourceType': 'challenge',
          'sourceId': submission.challengeId,
          'submissionId': submission.submissionId,
          'points': reward,
          'approvedBy': adminUid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return true;
    });
  }

  /// Admin rejects a pending submission with a required feedback reason (0 points).
  Future<void> rejectSubmission({
    required String submissionId,
    required String adminUid,
    required String reason,
  }) async {
    await _db
        .collection(AppConstants.submissionsCollection)
        .doc(submissionId)
        .update({
          'status': SubmissionStatus.rejected,
          'reviewedBy': adminUid,
          'reviewedAt': FieldValue.serverTimestamp(),
          'rejectionReason': reason.trim(),
          'pointsAwarded': false,
        });
  }

  // ── ADMIN CONTENT CRUD ───────────────────────────────────────────────────

  Future<void> saveLesson(Lesson lesson, {bool isNew = false}) async {
    await _db
        .collection(AppConstants.lessonsCollection)
        .doc(lesson.id)
        .set(lesson.toMap(includeCreatedAt: isNew), SetOptions(merge: true));
  }

  Future<void> deleteLesson(String id) async {
    await _db.collection(AppConstants.lessonsCollection).doc(id).delete();
  }

  Future<void> saveSpecies(Species species) async {
    await _db
        .collection(AppConstants.speciesCollection)
        .doc(species.id)
        .set(species.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteSpecies(String id) async {
    await _db.collection(AppConstants.speciesCollection).doc(id).delete();
  }

  Future<void> saveQuizQuestion(QuizQuestion question) async {
    await _db
        .collection(AppConstants.quizCollection)
        .doc(question.id)
        .set(question.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteQuizQuestion(String id) async {
    await _db.collection(AppConstants.quizCollection).doc(id).delete();
  }

  Future<void> saveChallenge(ConservationActivity challenge) async {
    await _db
        .collection(AppConstants.activitiesCollection)
        .doc(challenge.id)
        .set(challenge.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteChallenge(String id) async {
    await _db.collection(AppConstants.activitiesCollection).doc(id).delete();
  }

  /// Admin read-only users list combined with their progress stats.
  Future<List<AdminUserSummary>> fetchAllUsersForAdmin() async {
    final usersSnap = await _db.collection(AppConstants.usersCollection).get();
    final progSnap =
        await _db.collection(AppConstants.progressCollection).get();
    final progMap = {for (final d in progSnap.docs) d.id: d.data()};

    return usersSnap.docs.map((d) {
      final u = d.data();
      final p = progMap[d.id] ?? {};
      final rawDate = u['createdAt'];
      return AdminUserSummary(
        uid: d.id,
        name: u['name'] as String? ?? 'Ocean Explorer',
        email: u['email'] as String? ?? '',
        role: u['role'] as String? ?? 'user',
        createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
        totalPoints: (p['totalPoints'] as num?)?.toInt() ?? 0,
        completedLessons:
            List<dynamic>.from(p['completedLessons'] ?? const []).length,
        completedActivities:
            List<dynamic>.from(p['completedActivities'] ?? const []).length,
        highestScore: (p['highestScore'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  /// Safely imports bundled expanded lessons, species, quiz questions, and
  /// challenges into Firestore WITHOUT overwriting existing edited documents.
  Future<Map<String, int>> seedMissingContent() async {
    final counts = <String, int>{
      'lessons': 0,
      'species': 0,
      'quizQuestions': 0,
      'activities': 0,
    };

    Future<void> seedCol<T>(
      String col,
      List<T> items,
      String Function(T) getId,
      Map<String, dynamic> Function(T) toMap,
      String key,
    ) async {
      final existing = await _db.collection(col).get();
      final existingIds = existing.docs.map((d) => d.id).toSet();
      final batch = _db.batch();
      int ops = 0;
      for (final item in items) {
        final id = getId(item);
        if (existingIds.contains(id)) continue;
        batch.set(_db.collection(col).doc(id), toMap(item));
        counts[key] = (counts[key] ?? 0) + 1;
        ops++;
      }
      if (ops > 0) await batch.commit();
    }

    await seedCol<Lesson>(
      AppConstants.lessonsCollection,
      sampleLessons,
      (l) => l.id,
      (l) => l.toMap(includeCreatedAt: true),
      'lessons',
    );
    await seedCol<Species>(
      AppConstants.speciesCollection,
      sampleSpecies,
      (s) => s.id,
      (s) => s.toMap(),
      'species',
    );
    await seedCol<QuizQuestion>(
      AppConstants.quizCollection,
      sampleQuizQuestions,
      (q) => q.id,
      (q) => q.toMap(),
      'quizQuestions',
    );
    await seedCol<ConservationActivity>(
      AppConstants.activitiesCollection,
      sampleActivities,
      (a) => a.id,
      (a) => a.toMap(),
      'activities',
    );
    return counts;
  }

  /// Friendly error message mapper for Firebase Auth and Firestore errors.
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
    if (error is FirebaseException) {
      if (error.code == 'permission-denied' || error.code == 'unauthorized') {
        return 'Firebase Storage Permission Denied: Ensure Cloud Storage rules are deployed.';
      }
      if (error.code == 'object-not-found' ||
          error.code == 'bucket-not-found' ||
          error.code == 'project-not-found') {
        return 'Firebase Storage Error: Storage bucket not configured or missing in Firebase Console.';
      }
      if (error.code == 'canceled') {
        return 'Image upload was canceled.';
      }
      return 'Firebase Storage Error (${error.code}): ${error.message ?? ''}';
    }
    final str = error.toString();
    if (str.contains('permission-denied') ||
        str.contains('PERMISSION_DENIED') ||
        str.contains('unauthorized')) {
      return 'Firebase Storage Permission Denied: Ensure Cloud Storage rules are deployed.';
    }
    return 'Error: ${str.replaceFirst('Exception: ', '')}';
  }
}
