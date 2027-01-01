import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Manages real-time user challenge submissions and photo evidence uploads.
class ChallengeProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  StreamSubscription<List<ChallengeSubmission>>? _sub;

  List<ChallengeSubmission> submissions = [];
  bool isSubmitting = false;
  String errorMessage = '';

  void bindUser(String uid) {
    _sub?.cancel();
    _sub = _service
        .watchUserSubmissions(uid)
        .listen(
          (list) {
            submissions = list;
            notifyListeners();
          },
          onError: (e) {
            errorMessage = FirebaseService.friendlyError(e);
            notifyListeners();
          },
        );
  }

  /// Returns the most relevant submission for a challenge (latest first).
  ChallengeSubmission? latestFor(String challengeId) {
    for (final s in submissions) {
      if (s.challengeId == challengeId) return s;
    }
    return null;
  }

  String statusFor(String challengeId, List<String> completedActivities) {
    if (completedActivities.contains(challengeId)) {
      return SubmissionStatus.approved;
    }
    final latest = latestFor(challengeId);
    if (latest != null) return latest.status;
    return SubmissionStatus.notStarted;
  }

  Future<bool> startChallenge({
    required String uid,
    required String userName,
    required ConservationActivity challenge,
  }) async {
    isSubmitting = true;
    errorMessage = '';
    notifyListeners();
    try {
      await _service.startChallenge(
        uid: uid,
        userName: userName,
        challenge: challenge,
      );
      return true;
    } catch (e) {
      errorMessage = FirebaseService.friendlyError(e);
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> submitEvidence({
    required String uid,
    required String userName,
    required ConservationActivity challenge,
    required Uint8List imageBytes,
    required String description,
    String? existingSubmissionId,
  }) async {
    isSubmitting = true;
    errorMessage = '';
    notifyListeners();
    try {
      await _service.submitChallengeEvidence(
        uid: uid,
        userName: userName,
        challenge: challenge,
        imageBytes: imageBytes,
        description: description,
        existingSubmissionId: existingSubmissionId,
      );
      return true;
    } catch (e, stack) {
      debugPrint('submitEvidence error: $e\n$stack');
      errorMessage = FirebaseService.friendlyError(e);
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  void clear() {
    _sub?.cancel();
    _sub = null;
    submissions = [];
    isSubmitting = false;
    errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
