import 'package:cloud_firestore/cloud_firestore.dart';

/// Possible statuses for a conservation challenge submission.
class ChallengeStatus {
  ChallengeStatus._();

  static const String notStarted = 'Not Started';
  static const String inProgress = 'In Progress';
  static const String pendingReview = 'Pending Review';
  static const String completed = 'Completed';
  static const String rejected = 'Rejected';
}

/// Real-world conservation challenge stored in `challenges`.
class ChallengeModel {
  final String id;
  final String title;
  final String category;
  final String difficulty; // Easy, Medium, Hard
  final String duration;
  final int points;
  final String imageUrl;
  final String description;
  final List<String> steps;
  final String environmentalBenefits;
  final bool requiresPhotoEvidence;

  const ChallengeModel({
    required this.id,
    required this.title,
    required this.category,
    this.difficulty = 'Easy',
    required this.duration,
    required this.points,
    required this.imageUrl,
    required this.description,
    required this.steps,
    required this.environmentalBenefits,
    this.requiresPhotoEvidence = true,
  });

  factory ChallengeModel.fromMap(Map<String, dynamic> map, String id) {
    return ChallengeModel(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Conservation',
      difficulty: map['difficulty'] as String? ?? 'Easy',
      duration: map['duration'] as String? ?? '30 min',
      points: (map['points'] as num?)?.toInt() ?? 20,
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
      description: map['description'] as String? ?? '',
      steps: List<String>.from(map['steps'] ?? const []),
      environmentalBenefits:
          map['environmentalBenefits'] as String? ??
          'Helps protect marine habitats and reduce coastal waste.',
      requiresPhotoEvidence: map['requiresPhotoEvidence'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'duration': duration,
      'points': points,
      'imageUrl': imageUrl,
      'image': imageUrl,
      'description': description,
      'steps': steps,
      'environmentalBenefits': environmentalBenefits,
      'requiresPhotoEvidence': requiresPhotoEvidence,
    };
  }
}

/// User challenge submission stored in `challenge_submissions`.
/// Photo evidence is never auto-verified; admins approve/reject submissions.
class ChallengeSubmissionModel {
  final String id;
  final String challengeId;
  final String challengeTitle;
  final String userId;
  final String userName;
  final String status; // In Progress, Pending Review, Completed, Rejected
  final String photoUrl;
  final String reflection;
  final String adminFeedback;
  final int rewardPoints;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  const ChallengeSubmissionModel({
    required this.id,
    required this.challengeId,
    required this.challengeTitle,
    required this.userId,
    required this.userName,
    required this.status,
    this.photoUrl = '',
    this.reflection = '',
    this.adminFeedback = '',
    this.rewardPoints = 0,
    required this.submittedAt,
    this.reviewedAt,
  });

  factory ChallengeSubmissionModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    final submitted = map['submittedAt'];
    final reviewed = map['reviewedAt'];
    return ChallengeSubmissionModel(
      id: id,
      challengeId: map['challengeId'] as String? ?? '',
      challengeTitle: map['challengeTitle'] as String? ?? 'Challenge',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Explorer',
      status: map['status'] as String? ?? ChallengeStatus.pendingReview,
      photoUrl: map['photoUrl'] as String? ?? '',
      reflection: map['reflection'] as String? ?? '',
      adminFeedback: map['adminFeedback'] as String? ?? '',
      rewardPoints: (map['rewardPoints'] as num?)?.toInt() ?? 0,
      submittedAt: submitted is Timestamp ? submitted.toDate() : DateTime.now(),
      reviewedAt: reviewed is Timestamp ? reviewed.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'challengeId': challengeId,
      'challengeTitle': challengeTitle,
      'userId': userId,
      'userName': userName,
      'status': status,
      'photoUrl': photoUrl,
      'reflection': reflection,
      'adminFeedback': adminFeedback,
      'rewardPoints': rewardPoints,
      'submittedAt': FieldValue.serverTimestamp(),
    };
  }
}
