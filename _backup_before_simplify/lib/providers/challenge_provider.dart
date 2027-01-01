import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/constants/seed_challenges.dart';
import '../models/challenge_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Manages real-world conservation challenges, photo evidence uploads,
/// and live Firestore submission statuses.
class ChallengeProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  StreamSubscription<List<ChallengeSubmissionModel>>? _sub;
  List<ChallengeModel> _challenges = List.from(seedChallenges);
  List<ChallengeSubmissionModel> _userSubmissions = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String _errorMessage = '';

  ChallengeProvider({
    FirestoreService? firestoreService,
    StorageService? storageService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _storageService = storageService ?? StorageService();

  List<ChallengeModel> get challenges => _challenges;
  List<ChallengeSubmissionModel> get userSubmissions => _userSubmissions;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String get errorMessage => _errorMessage;

  Future<void> loadChallenges() async {
    _isLoading = true;
    notifyListeners();
    try {
      _challenges = await _firestoreService.fetchChallenges();
    } catch (e) {
      _challenges = List.from(seedChallenges);
      debugPrint('ChallengeProvider fallback to seed data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void bindUser(String uid) {
    _sub?.cancel();
    _sub = _firestoreService
        .watchUserSubmissions(uid)
        .listen(
          (list) {
            _userSubmissions = list;
            notifyListeners();
          },
          onError: (e) {
            debugPrint('ChallengeProvider stream error: $e');
          },
        );
  }

  ChallengeSubmissionModel? latestSubmissionFor(String challengeId) {
    for (final s in _userSubmissions) {
      if (s.challengeId == challengeId) return s;
    }
    return null;
  }

  String statusFor(String challengeId, List<String> completedActivities) {
    if (completedActivities.contains(challengeId)) {
      return ChallengeStatus.completed;
    }
    final latest = latestSubmissionFor(challengeId);
    if (latest != null) return latest.status;
    return ChallengeStatus.notStarted;
  }

  Future<bool> startChallenge({
    required ChallengeModel challenge,
    required String userId,
    required String userName,
  }) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = '';
    notifyListeners();
    try {
      await _firestoreService.submitChallenge(
        challenge: challenge,
        userId: userId,
        userName: userName,
        photoUrl: '',
        reflection: '',
        status: ChallengeStatus.inProgress,
      );
      return true;
    } catch (e) {
      _errorMessage =
          'Unable to start challenge. Please check your connection.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Uploads photo evidence (if provided) and submits challenge for admin review.
  /// Never auto-approves or auto-awards points before review.
  Future<bool> submitEvidence({
    required ChallengeModel challenge,
    required String userId,
    required String userName,
    required String reflection,
    Uint8List? imageBytes,
    String? existingSubmissionId,
  }) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = '';
    notifyListeners();

    try {
      String photoUrl = '';
      if (imageBytes != null) {
        photoUrl = await _storageService.uploadChallengeEvidence(
          uid: userId,
          challengeId: challenge.id,
          bytes: imageBytes,
        );
      }

      if (existingSubmissionId != null && existingSubmissionId.isNotEmpty) {
        await _firestoreService.updateChallengeSubmission(
          submissionId: existingSubmissionId,
          status: ChallengeStatus.pendingReview,
          photoUrl: photoUrl.isEmpty ? null : photoUrl,
          reflection: reflection,
        );
      } else {
        await _firestoreService.submitChallenge(
          challenge: challenge,
          userId: userId,
          userName: userName,
          photoUrl: photoUrl,
          reflection: reflection,
          status: ChallengeStatus.pendingReview,
        );
      }

      await _firestoreService.addNotification(
        userId: userId,
        title: 'Submission Received',
        body:
            'Your "${challenge.title}" evidence is now Pending Review. Points are awarded once approved.',
        type: 'challenge',
      );
      return true;
    } catch (e) {
      _errorMessage =
          'Could not submit evidence. Please verify Firebase Storage & Firestore rules.';
      debugPrint('submitEvidence error: $e');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clear() {
    _sub?.cancel();
    _sub = null;
    _userSubmissions = [];
    _errorMessage = '';
    _isSubmitting = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
