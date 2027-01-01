import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Real-time state provider for the Admin Dashboard (submissions, users, CRUD).
class AdminProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  StreamSubscription<List<ChallengeSubmission>>? _sub;

  List<ChallengeSubmission> allSubmissions = [];
  List<AdminUserSummary> users = [];
  bool isLoading = false;
  String errorMessage = '';

  int get pendingCount =>
      allSubmissions.where((s) => s.status == SubmissionStatus.pending).length;
  int get approvedCount =>
      allSubmissions.where((s) => s.status == SubmissionStatus.approved).length;
  int get rejectedCount =>
      allSubmissions.where((s) => s.status == SubmissionStatus.rejected).length;

  void startListening() {
    _sub?.cancel();
    _sub = _service.watchAllSubmissions().listen(
      (list) {
        allSubmissions = list;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = FirebaseService.friendlyError(e);
        notifyListeners();
      },
    );
    loadUsers();
  }

  Future<void> loadUsers() async {
    isLoading = true;
    notifyListeners();
    try {
      users = await _service.fetchAllUsersForAdmin();
      errorMessage = '';
    } catch (e) {
      errorMessage = FirebaseService.friendlyError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> approveSubmission(
    ChallengeSubmission submission,
    String adminUid,
  ) async {
    try {
      final ok = await _service.approveSubmission(
        submission: submission,
        adminUid: adminUid,
      );
      if (ok) await loadUsers();
      return ok;
    } catch (e) {
      errorMessage = FirebaseService.friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectSubmission(
    String submissionId,
    String adminUid,
    String reason,
  ) async {
    try {
      await _service.rejectSubmission(
        submissionId: submissionId,
        adminUid: adminUid,
        reason: reason,
      );
      return true;
    } catch (e) {
      errorMessage = FirebaseService.friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, int>?> seedMissingContent() async {
    try {
      return await _service.seedMissingContent();
    } catch (e) {
      errorMessage = FirebaseService.friendlyError(e);
      notifyListeners();
      return null;
    }
  }

  void clear() {
    _sub?.cancel();
    _sub = null;
    allSubmissions = [];
    users = [];
    errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
