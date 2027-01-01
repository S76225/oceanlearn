import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Simple content section inside a Lesson (heading, paragraph, optional image).
class LessonSection {
  final String heading;
  final String body;
  final String imageUrl;

  const LessonSection({
    required this.heading,
    required this.body,
    this.imageUrl = '',
  });

  factory LessonSection.fromMap(Map<String, dynamic> map) {
    return LessonSection(
      heading: map['heading'] as String? ?? '',
      body: map['body'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'heading': heading,
    'body': body,
    'imageUrl': imageUrl,
  };
}

/// Rich educational lesson stored in Firestore (`lessons`).
/// Supports both structured multi-section lessons and legacy `content` text.
class Lesson {
  final String id;
  final String title;
  final String category;
  final String duration;
  final int points;
  final String imageUrl;
  final String description;
  final String introduction;
  final String content; // Legacy fallback text
  final List<LessonSection> sections;
  final List<String> interestingFacts;
  final List<String> keyTakeaways;
  final List<String> references;
  final bool isPublished;

  const Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    this.points = 10,
    required this.imageUrl,
    required this.description,
    this.introduction = '',
    this.content = '',
    this.sections = const [],
    this.interestingFacts = const [],
    this.keyTakeaways = const [],
    this.references = const [],
    this.isPublished = true,
  });

  factory Lesson.fromMap(Map<String, dynamic> map, String id) {
    final rawSections = map['sections'];
    final parsedSections = <LessonSection>[];
    if (rawSections is List) {
      for (final s in rawSections) {
        if (s is Map) {
          parsedSections.add(
            LessonSection.fromMap(Map<String, dynamic>.from(s)),
          );
        }
      }
    }

    return Lesson(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Marine Ecosystems',
      duration: map['duration'] as String? ?? '6 min',
      points: (map['points'] as num?)?.toInt() ?? 10,
      imageUrl:
          (map['coverImage'] ?? map['imageUrl'] ?? map['image'] ?? '')
              as String,
      description: map['description'] as String? ?? '',
      introduction: map['introduction'] as String? ?? '',
      content: map['content'] as String? ?? '',
      sections: parsedSections,
      interestingFacts: List<String>.from(map['interestingFacts'] ?? const []),
      keyTakeaways: List<String>.from(map['keyTakeaways'] ?? const []),
      references: List<String>.from(map['references'] ?? const []),
      isPublished: map['isPublished'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = false}) {
    final data = <String, dynamic>{
      'id': id,
      'title': title,
      'category': category,
      'duration': duration,
      'points': points,
      'coverImage': imageUrl,
      'imageUrl': imageUrl,
      'description': description,
      'introduction': introduction,
      'content': content,
      'sections': sections.map((s) => s.toMap()).toList(),
      'interestingFacts': interestingFacts,
      'keyTakeaways': keyTakeaways,
      'references': references,
      'isPublished': isPublished,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (includeCreatedAt) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    return data;
  }
}

/// Marine species profile stored in Firestore (`marine_species`).
class Species {
  final String id;
  final String name;
  final String scientificName;
  final String category;
  final String status;
  final String habitat;
  final String diet;
  final String distribution;
  final String description;
  final String threats;
  final String conservationMethods;
  final String fact;
  final String sourceReference;
  final String imageUrl;
  final bool foundInMalaysia;

  const Species({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.category,
    required this.status,
    required this.habitat,
    required this.diet,
    this.distribution = 'Tropical coastal waters',
    required this.description,
    this.threats = '',
    this.conservationMethods = '',
    required this.fact,
    this.sourceReference = 'IUCN Red List / NOAA',
    required this.imageUrl,
    this.foundInMalaysia = false,
  });

  factory Species.fromMap(Map<String, dynamic> map, String id) {
    return Species(
      id: id,
      name: map['name'] as String? ?? '',
      scientificName: map['scientificName'] as String? ?? '',
      category: map['category'] as String? ?? 'Fish',
      status: map['status'] as String? ?? 'Least Concern',
      habitat: map['habitat'] as String? ?? '',
      diet: map['diet'] as String? ?? '',
      distribution: map['distribution'] as String? ?? 'Tropical coastal waters',
      description: map['description'] as String? ?? '',
      threats: map['threats'] as String? ?? '',
      conservationMethods: map['conservationMethods'] as String? ?? '',
      fact: map['fact'] as String? ?? '',
      sourceReference:
          map['sourceReference'] as String? ?? 'IUCN Red List / NOAA',
      imageUrl: (map['imageUrl'] ?? map['image'] ?? '') as String,
      foundInMalaysia: map['foundInMalaysia'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'scientificName': scientificName,
    'category': category,
    'status': status,
    'habitat': habitat,
    'diet': diet,
    'distribution': distribution,
    'description': description,
    'threats': threats,
    'conservationMethods': conservationMethods,
    'fact': fact,
    'sourceReference': sourceReference,
    'imageUrl': imageUrl,
    'foundInMalaysia': foundInMalaysia,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// Multiple-choice quiz question stored in Firestore (`quiz_questions`).
class QuizQuestion {
  final String id;
  final String question;
  final String category;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String imageUrl;

  const QuizQuestion({
    required this.id,
    required this.question,
    this.category = 'General',
    required this.options,
    required this.answerIndex,
    required this.explanation,
    this.imageUrl = '',
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map, String id) {
    return QuizQuestion(
      id: id,
      question: map['question'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      options: List<String>.from(map['options'] ?? const []),
      answerIndex:
          ((map['answerIndex'] ?? map['answer']) as num?)?.toInt() ?? 0,
      explanation: map['explanation'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'question': question,
    'category': category,
    'options': options,
    'answerIndex': answerIndex,
    'answer': answerIndex,
    'explanation': explanation,
    'imageUrl': imageUrl,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// Saved quiz attempt stored in Firestore (`quiz_results`).
class QuizResult {
  final String id;
  final String userId;
  final int score;
  final int totalQuestions;
  final int pointsEarned;
  final DateTime completedAt;

  const QuizResult({
    required this.id,
    required this.userId,
    required this.score,
    required this.totalQuestions,
    required this.pointsEarned,
    required this.completedAt,
  });

  int get percentage =>
      totalQuestions == 0 ? 0 : ((score / totalQuestions) * 100).round();

  factory QuizResult.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['completedAt'];
    DateTime date = DateTime.now();
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is DateTime) {
      date = rawDate;
    }
    return QuizResult(
      id: id,
      userId: map['userId'] as String? ?? '',
      score: (map['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (map['totalQuestions'] as num?)?.toInt() ?? 10,
      pointsEarned: (map['pointsEarned'] as num?)?.toInt() ?? 0,
      completedAt: date,
    );
  }
}

/// Conservation challenge / activity stored in Firestore (`activities`).
class ConservationActivity {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String duration;
  final String description;
  final String environmentalBenefits;
  final String evidenceInstructions;
  final List<String> steps;
  final int points;
  final String imageUrl;
  final bool isActive;

  const ConservationActivity({
    required this.id,
    required this.title,
    required this.category,
    this.difficulty = 'Easy',
    this.duration = '1 day',
    required this.description,
    this.environmentalBenefits = '',
    this.evidenceInstructions =
        'Upload a clear photo showing your completed conservation action.',
    required this.steps,
    required this.points,
    required this.imageUrl,
    this.isActive = true,
  });

  factory ConservationActivity.fromMap(Map<String, dynamic> map, String id) {
    return ConservationActivity(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Conservation',
      difficulty: map['difficulty'] as String? ?? 'Easy',
      duration: map['duration'] as String? ?? '1 day',
      description: map['description'] as String? ?? '',
      environmentalBenefits: map['environmentalBenefits'] as String? ?? '',
      evidenceInstructions:
          map['evidenceInstructions'] as String? ??
          'Upload a clear photo showing your completed conservation action.',
      steps: List<String>.from(map['steps'] ?? const []),
      points: (map['points'] as num?)?.toInt() ?? 20,
      imageUrl: (map['imageUrl'] ?? map['image'] ?? '') as String,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'difficulty': difficulty,
    'duration': duration,
    'description': description,
    'environmentalBenefits': environmentalBenefits,
    'evidenceInstructions': evidenceInstructions,
    'steps': steps,
    'points': points,
    'imageUrl': imageUrl,
    'isActive': isActive,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// Possible statuses for a photo-evidence challenge submission.
class SubmissionStatus {
  SubmissionStatus._();

  static const String notStarted = 'not_started';
  static const String inProgress = 'in_progress';
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';

  static String label(String status) {
    switch (status) {
      case inProgress:
        return 'IN PROGRESS';
      case pending:
        return 'PENDING APPROVAL';
      case approved:
        return 'APPROVED';
      case rejected:
        return 'REJECTED';
      default:
        return 'NOT STARTED';
    }
  }
}

/// User challenge submission stored in `challenge_submissions`.
class ChallengeSubmission {
  final String submissionId;
  final String userId;
  final String userName;
  final String challengeId;
  final String challengeTitle;
  final String evidenceStoragePath;
  final String description;
  final int rewardPoints;
  final String status; // in_progress, pending, approved, rejected
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String reviewedBy;
  final String rejectionReason;
  final bool pointsAwarded;

  const ChallengeSubmission({
    required this.submissionId,
    required this.userId,
    required this.userName,
    required this.challengeId,
    required this.challengeTitle,
    this.evidenceStoragePath = '',
    this.description = '',
    required this.rewardPoints,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewedBy = '',
    this.rejectionReason = '',
    this.pointsAwarded = false,
  });

  factory ChallengeSubmission.fromMap(Map<String, dynamic> map, String id) {
    final sub = map['submittedAt'];
    final rev = map['reviewedAt'];
    return ChallengeSubmission(
      submissionId: map['submissionId'] as String? ?? id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Ocean Explorer',
      challengeId: map['challengeId'] as String? ?? '',
      challengeTitle: map['challengeTitle'] as String? ?? 'Challenge',
      evidenceStoragePath: map['evidenceStoragePath'] as String? ?? '',
      description: map['description'] as String? ?? '',
      rewardPoints: (map['rewardPoints'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? SubmissionStatus.pending,
      submittedAt: sub is Timestamp ? sub.toDate() : DateTime.now(),
      reviewedAt: rev is Timestamp ? rev.toDate() : null,
      reviewedBy: map['reviewedBy'] as String? ?? '',
      rejectionReason: map['rejectionReason'] as String? ?? '',
      pointsAwarded: map['pointsAwarded'] as bool? ?? false,
    );
  }
}

/// Summary row for the Admin "View Users" screen (read-only).
class AdminUserSummary {
  final String uid;
  final String name;
  final String email;
  final String role;
  final DateTime? createdAt;
  final int totalPoints;
  final int completedLessons;
  final int completedActivities;
  final int highestScore;

  const AdminUserSummary({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.createdAt,
    this.totalPoints = 0,
    this.completedLessons = 0,
    this.completedActivities = 0,
    this.highestScore = 0,
  });
}

/// Represents a marine animal or decoration inside the Virtual Aquarium.
class AquariumCreature {
  final String id;
  final String name;
  final String scientificName;
  final int requiredPoints;
  final String
  type; // fish, clownfish, coral, turtle, dolphin, shark, whale_shark
  final String info;
  final Color primaryColor;
  final Color accentColor;
  final double depthRatio;
  final double speed;
  final double size;

  const AquariumCreature({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.requiredPoints,
    required this.type,
    required this.info,
    required this.primaryColor,
    required this.accentColor,
    required this.depthRatio,
    required this.speed,
    required this.size,
  });

  static const List<AquariumCreature> all = [
    AquariumCreature(
      id: 'tropical_fish',
      name: 'Small Tropical Fish',
      scientificName: 'Chromis viridis',
      requiredPoints: 0,
      type: 'fish',
      info: 'Small reef fish live in groups above healthy coral heads.',
      primaryColor: Color(0xFF38BDF8),
      accentColor: Color(0xFFFDE047),
      depthRatio: 0.30,
      speed: 1.2,
      size: 42,
    ),
    AquariumCreature(
      id: 'clownfish',
      name: 'Clownfish',
      scientificName: 'Amphiprion ocellaris',
      requiredPoints: 20,
      type: 'clownfish',
      info: 'Clownfish live safely among stinging sea anemone tentacles.',
      primaryColor: Color(0xFFFF7A3D),
      accentColor: Color(0xFFFFFFFF),
      depthRatio: 0.62,
      speed: 0.9,
      size: 46,
    ),
    AquariumCreature(
      id: 'coral_decoration',
      name: 'Coral Decoration',
      scientificName: 'Acropora coral',
      requiredPoints: 50,
      type: 'coral',
      info: 'Coral reefs shelter around 25% of all marine species.',
      primaryColor: Color(0xFFFF6B81),
      accentColor: Color(0xFF00C2A8),
      depthRatio: 0.88,
      speed: 0.5,
      size: 90,
    ),
    AquariumCreature(
      id: 'sea_turtle',
      name: 'Sea Turtle',
      scientificName: 'Eretmochelys imbricata',
      requiredPoints: 80,
      type: 'turtle',
      info: 'Sea turtles nest on Malaysian beaches like Redang and Tioman.',
      primaryColor: Color(0xFF22C55E),
      accentColor: Color(0xFF14532D),
      depthRatio: 0.44,
      speed: 0.55,
      size: 70,
    ),
    AquariumCreature(
      id: 'dolphin',
      name: 'Dolphin',
      scientificName: 'Tursiops truncatus',
      requiredPoints: 120,
      type: 'dolphin',
      info: 'Dolphins use echolocation sound waves to navigate underwater.',
      primaryColor: Color(0xFF93C5FD),
      accentColor: Color(0xFFE0F2FE),
      depthRatio: 0.24,
      speed: 0.85,
      size: 88,
    ),
    AquariumCreature(
      id: 'reef_shark',
      name: 'Reef Shark',
      scientificName: 'Carcharhinus melanopterus',
      requiredPoints: 160,
      type: 'shark',
      info: 'Blacktip reef sharks keep coral reef food webs balanced.',
      primaryColor: Color(0xFF64748B),
      accentColor: Color(0xFF0F172A),
      depthRatio: 0.52,
      speed: 0.72,
      size: 98,
    ),
    AquariumCreature(
      id: 'whale_shark',
      name: 'Whale Shark',
      scientificName: 'Rhincodon typus',
      requiredPoints: 200,
      type: 'whale_shark',
      info: 'The largest living fish on Earth is a gentle plankton feeder.',
      primaryColor: Color(0xFF1E3A8A),
      accentColor: Color(0xFFBAE6FD),
      depthRatio: 0.36,
      speed: 0.38,
      size: 132,
    ),
  ];

  static List<AquariumCreature> unlockedFor(int points) =>
      all.where((c) => points >= c.requiredPoints).toList();

  static AquariumCreature? nextLocked(int points) {
    for (final c in all) {
      if (points < c.requiredPoints) return c;
    }
    return null;
  }
}

/// Simple achievement badge checked directly using total points.
class Achievement {
  final String title;
  final String description;
  final int requiredPoints;
  final IconData icon;
  final Color color;

  const Achievement({
    required this.title,
    required this.description,
    required this.requiredPoints,
    required this.icon,
    required this.color,
  });

  static const List<Achievement> all = [
    Achievement(
      title: 'First Dive',
      description: 'Earn your first 10 points.',
      requiredPoints: 10,
      icon: Icons.waves_rounded,
      color: Color(0xFF00B4D8),
    ),
    Achievement(
      title: 'Ocean Explorer',
      description: 'Reach 50 total points.',
      requiredPoints: 50,
      icon: Icons.explore_rounded,
      color: Color(0xFF00C2A8),
    ),
    Achievement(
      title: 'Marine Guardian',
      description: 'Reach 100 total points.',
      requiredPoints: 100,
      icon: Icons.shield_rounded,
      color: Color(0xFF0077B6),
    ),
    Achievement(
      title: 'Ocean Hero',
      description: 'Reach 150 total points.',
      requiredPoints: 150,
      icon: Icons.volunteer_activism_rounded,
      color: Color(0xFFFF805D),
    ),
    Achievement(
      title: 'Ocean Master',
      description: 'Reach 200 total points.',
      requiredPoints: 200,
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFF59E0B),
    ),
  ];
}

String getUserLevel(int points) {
  if (points >= 200) return 'Ocean Master';
  if (points >= 150) return 'Ocean Hero';
  if (points >= 100) return 'Marine Guardian';
  if (points >= 50) return 'Ocean Explorer';
  if (points >= 10) return 'First Diver';
  return 'Beginner';
}

double getLevelProgress(int points) {
  if (points >= 200) return 1.0;
  if (points >= 150) return (points - 150) / 50;
  if (points >= 100) return (points - 100) / 50;
  if (points >= 50) return (points - 50) / 50;
  if (points >= 10) return (points - 10) / 40;
  return points / 10;
}

/// Simple result class for completing a lesson (replaces Dart 3 record type).
class LessonCompletionResult {
  final bool awarded;
  final int newTotalPoints;

  const LessonCompletionResult({
    required this.awarded,
    required this.newTotalPoints,
  });
}

/// Simple feedback class returned to the Lesson Details screen.
class LessonProgressFeedback {
  final bool awarded;
  final bool failed;
  final String message;

  const LessonProgressFeedback({
    required this.awarded,
    required this.failed,
    required this.message,
  });
}

/// Simple result class for saving a quiz attempt (replaces Dart 3 record type).
class QuizSaveResult {
  final int pointsEarned;
  final int newHigh;
  final int newTotalPoints;

  const QuizSaveResult({
    required this.pointsEarned,
    required this.newHigh,
    required this.newTotalPoints,
  });
}

/// Simple feedback class returned to the Quiz screen.
class QuizSaveFeedback {
  final bool saved;
  final int pointsEarned;
  final int newHigh;
  final String error;

  const QuizSaveFeedback({
    required this.saved,
    required this.pointsEarned,
    required this.newHigh,
    required this.error,
  });
}
