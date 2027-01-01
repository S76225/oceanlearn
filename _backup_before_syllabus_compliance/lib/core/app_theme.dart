import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// OceanLearn colour palette — preserved exactly from the redesigned theme.
class AppColors {
  AppColors._();

  static const Color deepOceanNavy = Color(0xFF032B43);
  static const Color oceanBlue = Color(0xFF0077B6);
  static const Color brightAqua = Color(0xFF00B4D8);
  static const Color turquoise = Color(0xFF00C2A8);
  static const Color lightMint = Color(0xFFCAF0F8);
  static const Color coralOrange = Color(0xFFFF805D);
  static const Color sandWhite = Color(0xFFF5FAFC);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF102A43);
  static const Color mutedText = Color(0xFF486581);
  static const Color subtleBorder = Color(0xFFDCEEF5);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFDC2626);

  // Dark mode colours
  static const Color darkBackground = Color(0xFF061B29);
  static const Color darkSurface = Color(0xFF0C2B40);
  static const Color darkCard = Color(0xFF103752);
  static const Color darkBorder = Color(0xFF1D4E6E);
  static const Color darkMutedText = Color(0xFF9FB9C9);

  // Reusable gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepOceanNavy, oceanBlue, brightAqua],
  );

  static const LinearGradient aquariumGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0096C7), Color(0xFF005F8C), deepOceanNavy],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [turquoise, Color(0xFF00A896)],
  );

  /// Returns a clear colour for IUCN conservation status badges.
  static Color statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('critically')) return const Color(0xFFB91C1C);
    if (lower.contains('endangered')) return const Color(0xFFEA580C);
    if (lower.contains('vulnerable')) return const Color(0xFFD97706);
    if (lower.contains('near threatened')) return const Color(0xFF0284C7);
    return successGreen;
  }
}

/// Bundled local marine images so key visuals work offline.
class AppAssets {
  AppAssets._();

  static const String heroOcean = 'assets/images/hero_ocean.jpg';
  static const String aquariumBg = 'assets/images/aquarium_bg.jpg';
}

/// Shared app labels and filter lists.
class AppConstants {
  AppConstants._();

  static const String appName = 'OceanLearn';
  static const String tagline = 'Explore. Learn. Protect.';
  static const String sdgLabel = 'SDG 14 – Life Below Water';
  static const String courseCode = 'CSM3114';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String lessonsCollection = 'lessons';
  static const String speciesCollection = 'marine_species';
  static const String quizCollection = 'quiz_questions';
  static const String quizResultsCollection = 'quiz_results';
  static const String activitiesCollection = 'activities';
  static const String submissionsCollection = 'challenge_submissions';
  static const String progressCollection = 'user_progress';
  static const String favouritesCollection = 'favourites';
  static const String rewardTransactionsCollection = 'reward_transactions';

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
    'Mangrove Forests',
    'SDG 14',
  ];

  static const List<String> speciesCategories = [
    'All',
    'Turtle',
    'Fish',
    'Mammal',
    'Shark & Ray',
    'Invertebrate',
    'Coral',
  ];

  static const List<String> conservationStatuses = [
    'Critically Endangered',
    'Endangered',
    'Vulnerable',
    'Near Threatened',
    'Least Concern',
  ];

  static const List<String> difficultyLevels = ['Easy', 'Medium', 'Hard'];
}

/// Material 3 Light and Dark themes using Plus Jakarta Sans.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.oceanBlue,
        primary: AppColors.oceanBlue,
        secondary: AppColors.turquoise,
        tertiary: AppColors.coralOrange,
        surface: AppColors.pureWhite,
      ),
      scaffoldBackgroundColor: AppColors.sandWhite,
      textTheme: textTheme.copyWith(
        headlineMedium: textTheme.headlineMedium?.copyWith(
          color: AppColors.deepOceanNavy,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          color: AppColors.deepOceanNavy,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          color: AppColors.deepOceanNavy,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: AppColors.darkText,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: AppColors.darkText,
          height: 1.55,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: AppColors.mutedText,
          height: 1.45,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.sandWhite,
        foregroundColor: AppColors.deepOceanNavy,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.deepOceanNavy,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.subtleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.oceanBlue, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.coralOrange,
          foregroundColor: AppColors.pureWhite,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.oceanBlue,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: AppColors.oceanBlue, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.deepOceanNavy,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brightAqua,
        brightness: Brightness.dark,
        primary: AppColors.brightAqua,
        secondary: AppColors.turquoise,
        tertiary: AppColors.coralOrange,
        surface: AppColors.darkSurface,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: textTheme.copyWith(
        headlineMedium: textTheme.headlineMedium?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: const Color(0xFFE6F4FA),
          height: 1.55,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: AppColors.darkMutedText,
          height: 1.45,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.pureWhite,
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.pureWhite,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.brightAqua, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.coralOrange,
          foregroundColor: AppColors.pureWhite,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brightAqua,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: AppColors.brightAqua, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
