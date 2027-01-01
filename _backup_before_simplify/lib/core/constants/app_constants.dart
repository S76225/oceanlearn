import 'package:flutter/material.dart';

/// OceanLearn Brand Color Palette & Visual Constants
/// Inspired by deep ocean gradients, tropical coral reefs, and clean educational surfaces.
class AppColors {
  AppColors._();

  // Brand Palette
  static const Color deepOceanNavy = Color(0xFF032B43);
  static const Color oceanBlue = Color(0xFF0077B6);
  static const Color brightAqua = Color(0xFF00B4D8);
  static const Color turquoise = Color(0xFF00C2A8);
  static const Color lightMint = Color(0xFFCAF0F8);
  static const Color coralOrange = Color(0xFFFF805D);
  static const Color sandWhite = Color(0xFFF5FAFC);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF102A43);
  static const Color successGreen = Color(0xFF16A34A);

  // Supporting Neutrals & Semantic Colors
  static const Color mutedText = Color(0xFF486581);
  static const Color subtleBorder = Color(0xFFDCEEF5);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color criticallyEndangered = Color(0xFFB91C1C);
  static const Color endangered = Color(0xFFEA580C);
  static const Color vulnerable = Color(0xFFD97706);
  static const Color nearThreatened = Color(0xFF0284C7);
  static const Color leastConcern = Color(0xFF16A34A);

  // Dark Mode Palette
  static const Color darkBackground = Color(0xFF061B29);
  static const Color darkSurface = Color(0xFF0C2B40);
  static const Color darkCard = Color(0xFF103752);
  static const Color darkBorder = Color(0xFF1D4E6E);
  static const Color darkMutedText = Color(0xFF9FB9C9);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepOceanNavy, oceanBlue, brightAqua],
  );

  static const LinearGradient deepGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [oceanBlue, deepOceanNavy],
  );

  static const LinearGradient aquariumGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0096C7), Color(0xFF005F8C), deepOceanNavy],
  );

  static const LinearGradient coralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9671), coralOrange],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [turquoise, Color(0xFF00A896)],
  );

  /// Returns an accessible color badge for IUCN conservation status labels.
  static Color statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('critically')) return criticallyEndangered;
    if (lower.contains('endangered')) return endangered;
    if (lower.contains('vulnerable')) return vulnerable;
    if (lower.contains('near threatened')) return nearThreatened;
    if (lower.contains('data deficient')) return mutedText;
    return leastConcern;
  }
}

/// Centralized asset paths for offline-capable bundled visuals.
class AppAssets {
  AppAssets._();

  static const String heroOcean = 'assets/images/hero_ocean.jpg';
  static const String onboardingExplore =
      'assets/images/onboarding_explore.jpg';
  static const String onboardingLearn = 'assets/images/onboarding_learn.jpg';
  static const String onboardingProtect =
      'assets/images/onboarding_protect.jpg';
  static const String aquariumBg = 'assets/images/aquarium_bg.jpg';
}

/// App-wide constants, limits, and collection names.
class AppConstants {
  AppConstants._();

  static const String appName = 'OceanLearn';
  static const String tagline = 'Explore. Learn. Protect.';
  static const String sdgLabel = 'SDG 14 – Life Below Water';
  static const String courseCode = 'CSM3114';

  // Firestore Collections
  static const String colUsers = 'users';
  static const String colPublicProfiles = 'public_profiles';
  static const String colLessons = 'lessons';
  static const String colSpecies = 'marine_species';
  static const String colQuizQuestions = 'quiz_questions';
  static const String colQuizResults = 'quiz_results';
  static const String colChallenges = 'challenges';
  static const String colChallengeSubmissions = 'challenge_submissions';
  static const String colUserProgress = 'user_progress';
  static const String colUserAchievements = 'user_achievements';
  static const String colUserBookmarks = 'user_bookmarks';
  static const String colAquariumUnlocks = 'aquarium_unlocks';
  static const String colEcoImpact = 'eco_impact';
  static const String colDailyFacts = 'daily_facts';
  static const String colNotifications = 'notifications';
  static const String colRewardTransactions = 'reward_transactions';

  // Gamification Thresholds
  static const int lessonPoints = 10;
  static const int quizPointsPerCorrectImprovement = 5;
  static const int quizQuestionCount = 10;

  // SharedPreferences Keys
  static const String prefOnboardingDone = 'onboarding_completed';
  static const String prefDarkMode = 'dark_mode_enabled';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefDailyReminder = 'daily_reminder_enabled';
  static const String prefAquariumSound = 'aquarium_sound_enabled';
  static const String prefLastLessonId = 'last_opened_lesson_id';

  // Learning Categories (8 required categories)
  static const List<String> learningCategories = [
    'All',
    'Marine Ecosystems',
    'Coral Reefs',
    'Ocean Pollution',
    'Marine Conservation',
    'Climate Change',
    'Endangered Marine Species',
    'Sustainable Fishing',
    'Marine Biodiversity in Malaysia',
  ];

  // Species Categories
  static const List<String> speciesCategories = [
    'All',
    'Turtle',
    'Fish',
    'Mammal',
    'Shark & Ray',
    'Invertebrate',
    'Coral',
  ];

  // IUCN Conservation Statuses
  static const List<String> conservationStatuses = [
    'All',
    'Critically Endangered',
    'Endangered',
    'Vulnerable',
    'Near Threatened',
    'Least Concern',
  ];

  // Quiz Categories
  static const List<String> quizCategories = [
    'Mixed Ocean Quiz',
    'Marine Ecosystems',
    'Coral Reefs',
    'Ocean Pollution',
    'Marine Conservation',
    'Malaysian Marine Life',
  ];

  static const List<String> quizDifficulties = ['Easy', 'Medium', 'Hard'];
}
