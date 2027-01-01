import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

/// Handles Firebase Storage uploads for profile photos and challenge evidence.
/// Uses `putData(Uint8List)` so uploads work seamlessly on both Android and Web.
class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  /// Uploads a user's avatar image to `profile_photos/{uid}/avatar.jpg`.
  Future<String> uploadProfilePhoto({
    required String uid,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    final ref = _storage.ref().child('profile_photos/$uid/avatar.jpg');
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return task.ref.getDownloadURL();
  }

  /// Uploads photo evidence for a conservation challenge submission.
  /// Stored under `challenge_evidence/{uid}/{challengeId}_{timestamp}.jpg`.
  Future<String> uploadChallengeEvidence({
    required String uid,
    required String challengeId,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref().child(
      'challenge_evidence/$uid/${challengeId}_$ts.jpg',
    );
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return task.ref.getDownloadURL();
  }
}
