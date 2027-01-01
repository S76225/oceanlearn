import 'package:flutter/material.dart';

/// User level progression helper aligned with OceanLearn requirements.
class UserLevelHelper {
  UserLevelHelper._();

  static const List<(int, String)> tiers = [
    (0, 'Beginner'),
    (10, 'First Diver'),
    (50, 'Ocean Explorer'),
    (100, 'Marine Guardian'),
    (150, 'Ocean Hero'),
    (200, 'Ocean Master'),
    (300, 'Ocean Legend'),
  ];

  static String levelForPoints(int points) {
    String level = 'Beginner';
    for (final tier in tiers) {
      if (points >= tier.$1) level = tier.$2;
    }
    return level;
  }

  static int? nextThreshold(int points) {
    for (final tier in tiers) {
      if (points < tier.$1) return tier.$1;
    }
    return null;
  }

  static double progressToNextLevel(int points) {
    int currentFloor = 0;
    int? ceiling;
    for (final tier in tiers) {
      if (points >= tier.$1) {
        currentFloor = tier.$1;
      } else {
        ceiling = tier.$1;
        break;
      }
    }
    if (ceiling == null) return 1.0;
    final span = ceiling - currentFloor;
    if (span <= 0) return 1.0;
    return ((points - currentFloor) / span).clamp(0.0, 1.0);
  }
}

/// Achievement badge definition and runtime unlock evaluation.
class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String conditionLabel;
  final IconData icon;
  final Color color;
  final int targetValue;
  final String
  metric; // points, lessons, quizzes, perfect, streak, challenges, aquarium

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.conditionLabel,
    required this.icon,
    required this.color,
    required this.targetValue,
    required this.metric,
  });

  /// Returns the user's current numeric progress toward this badge.
  int currentProgress({
    required int totalPoints,
    required int lessonsCompleted,
    required int quizzesAttempted,
    required int highestQuizScore,
    required int quizTotalQuestions,
    required int streakDays,
    required int challengesCompleted,
    required int aquariumUnlocked,
  }) {
    switch (metric) {
      case 'points':
        return totalPoints;
      case 'lessons':
        return lessonsCompleted;
      case 'quizzes':
        return quizzesAttempted;
      case 'perfect':
        return (quizTotalQuestions > 0 &&
                highestQuizScore >= quizTotalQuestions)
            ? 1
            : 0;
      case 'streak':
        return streakDays;
      case 'challenges':
        return challengesCompleted;
      case 'aquarium':
        return aquariumUnlocked;
      default:
        return totalPoints;
    }
  }

  static const List<AchievementModel> allBadges = [
    AchievementModel(
      id: 'first_dive',
      title: 'First Dive',
      description: 'Begin your ocean learning journey.',
      conditionLabel: 'Earn 10 points',
      icon: Icons.waves_rounded,
      color: Color(0xFF00B4D8),
      targetValue: 10,
      metric: 'points',
    ),
    AchievementModel(
      id: 'first_lesson',
      title: 'First Lesson',
      description: 'Complete your very first marine lesson.',
      conditionLabel: 'Complete 1 lesson',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF0077B6),
      targetValue: 1,
      metric: 'lessons',
    ),
    AchievementModel(
      id: 'quiz_champion',
      title: 'Quiz Champion',
      description: 'Test your knowledge across ocean topics.',
      conditionLabel: 'Complete 3 quizzes',
      icon: Icons.bolt_rounded,
      color: Color(0xFFFF805D),
      targetValue: 3,
      metric: 'quizzes',
    ),
    AchievementModel(
      id: 'perfect_score',
      title: 'Perfect Score',
      description: 'Achieve 100% accuracy in a 10-question quiz.',
      conditionLabel: 'Score 10/10 on a quiz',
      icon: Icons.verified_rounded,
      color: Color(0xFF16A34A),
      targetValue: 1,
      metric: 'perfect',
    ),
    AchievementModel(
      id: 'ocean_explorer',
      title: 'Ocean Explorer',
      description: 'Dive deeper into marine ecosystems.',
      conditionLabel: 'Earn 50 points',
      icon: Icons.explore_rounded,
      color: Color(0xFF00C2A8),
      targetValue: 50,
      metric: 'points',
    ),
    AchievementModel(
      id: 'turtle_protector',
      title: 'Turtle Protector',
      description: 'Read multiple lessons on marine protection.',
      conditionLabel: 'Complete 5 lessons',
      icon: Icons.shield_rounded,
      color: Color(0xFF059669),
      targetValue: 5,
      metric: 'lessons',
    ),
    AchievementModel(
      id: 'coral_guardian',
      title: 'Coral Guardian',
      description: 'Advance your conservation mastery.',
      conditionLabel: 'Earn 100 points',
      icon: Icons.eco_rounded,
      color: Color(0xFF0284C7),
      targetValue: 100,
      metric: 'points',
    ),
    AchievementModel(
      id: 'plastic_free_hero',
      title: 'Plastic-Free Hero',
      description: 'Complete approved real-world challenges.',
      conditionLabel: 'Complete 2 challenges',
      icon: Icons.recycling_rounded,
      color: Color(0xFF14B8A6),
      targetValue: 2,
      metric: 'challenges',
    ),
    AchievementModel(
      id: 'seven_day_streak',
      title: 'Seven-Day Streak',
      description: 'Stay committed to learning every day.',
      conditionLabel: '7-day learning streak',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFEA580C),
      targetValue: 7,
      metric: 'streak',
    ),
    AchievementModel(
      id: 'conservation_hero',
      title: 'Marine Conservation Hero',
      description: 'Lead by example in protecting SDG 14.',
      conditionLabel: 'Earn 150 points',
      icon: Icons.volunteer_activism_rounded,
      color: Color(0xFF0891B2),
      targetValue: 150,
      metric: 'points',
    ),
    AchievementModel(
      id: 'aquarium_collector',
      title: 'Aquarium Collector',
      description: 'Fill your virtual reef with marine life.',
      conditionLabel: 'Unlock 6 aquarium rewards',
      icon: Icons.water_rounded,
      color: Color(0xFF2563EB),
      targetValue: 6,
      metric: 'aquarium',
    ),
    AchievementModel(
      id: 'ocean_legend',
      title: 'Ocean Legend',
      description: 'Reach the pinnacle of OceanLearn mastery.',
      conditionLabel: 'Earn 300 points',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFF59E0B),
      targetValue: 300,
      metric: 'points',
    ),
  ];
}
