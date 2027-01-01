import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Represents a marine education lesson stored in Firestore (`lessons`).
class Lesson {
  final String id;
  final String title;
  final String category;
  final String duration;
  final int points;
  final String imageUrl;
  final String description;
  final String content;

  const Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    this.points = 10,
    required this.imageUrl,
    required this.description,
    required this.content,
  });

  factory Lesson.fromMap(Map<String, dynamic> map, String id) {
    return Lesson(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Marine Ecosystems',
      duration: map['duration'] as String? ?? '5 min',
      points: (map['points'] as num?)?.toInt() ?? 10,
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
      description: map['description'] as String? ?? '',
      content: map['content'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'duration': duration,
    'points': points,
    'imageUrl': imageUrl,
    'description': description,
    'content': content,
  };
}

/// Represents a marine species profile stored in Firestore (`marine_species`).
class Species {
  final String id;
  final String name;
  final String scientificName;
  final String category;
  final String status;
  final String habitat;
  final String diet;
  final String description;
  final String fact;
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
    required this.description,
    required this.fact,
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
      description: map['description'] as String? ?? '',
      fact: map['fact'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
      foundInMalaysia: map['foundInMalaysia'] as bool? ?? false,
    );
  }
}

/// Represents a multiple-choice quiz question stored in Firestore (`quiz_questions`).
class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map, String id) {
    return QuizQuestion(
      id: id,
      question: map['question'] as String? ?? '',
      options: List<String>.from(map['options'] ?? const []),
      answerIndex:
          ((map['answerIndex'] ?? map['answer']) as num?)?.toInt() ?? 0,
      explanation: map['explanation'] as String? ?? '',
    );
  }
}

/// Represents one saved quiz attempt in Firestore (`quiz_results`).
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

/// Represents a self-reported conservation activity stored in Firestore (`activities`).
class ConservationActivity {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<String> steps;
  final int points;
  final String imageUrl;

  const ConservationActivity({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.steps,
    required this.points,
    required this.imageUrl,
  });

  factory ConservationActivity.fromMap(Map<String, dynamic> map, String id) {
    return ConservationActivity(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Conservation',
      description: map['description'] as String? ?? '',
      steps: List<String>.from(map['steps'] ?? const []),
      points: (map['points'] as num?)?.toInt() ?? 20,
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
    );
  }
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

  /// Points-based unlocking schedule (all achievable from lessons, quiz & activities).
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

  /// Returns all creatures unlocked for the given total points.
  static List<AquariumCreature> unlockedFor(int points) {
    return all.where((c) => points >= c.requiredPoints).toList();
  }

  /// Returns the next locked reward, or null if all are unlocked.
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

/// Simple if-else helper to calculate the user's current level from total points.
String getUserLevel(int points) {
  if (points >= 200) return 'Ocean Master';
  if (points >= 150) return 'Ocean Hero';
  if (points >= 100) return 'Marine Guardian';
  if (points >= 50) return 'Ocean Explorer';
  if (points >= 10) return 'First Diver';
  return 'Beginner';
}

/// Simple progress value (0.0 to 1.0) toward the next level tier.
double getLevelProgress(int points) {
  if (points >= 200) return 1.0;
  if (points >= 150) return (points - 150) / 50;
  if (points >= 100) return (points - 100) / 50;
  if (points >= 50) return (points - 50) / 50;
  if (points >= 10) return (points - 10) / 40;
  return points / 10;
}
