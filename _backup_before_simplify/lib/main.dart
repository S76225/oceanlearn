import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/challenge_provider.dart';
import 'providers/leaderboard_provider.dart';
import 'providers/learning_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/species_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/notification_service.dart';

/// Application entry point.
/// Initializes Flutter bindings, Firebase (gracefully handling errors so the app
/// never stalls permanently on the splash screen), notifications, and MultiProvider.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  String? initError;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
    await NotificationService.instance.initialize();
  } catch (e) {
    initError = e.toString();
    debugPrint('Firebase initialization error: $e');
  }

  final themeProvider = ThemeProvider();
  await themeProvider.loadPreferences();

  final authProvider = AuthProvider();
  await authProvider.initialize(
    firebaseInitialized: firebaseReady,
    error: initError,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
        ChangeNotifierProvider(create: (_) => SpeciesProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => ChallengeProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => LeaderboardProvider()),
      ],
      child: const OceanLearnApp(),
    ),
  );
}

/// Root MaterialApp configuring Material 3 OceanLearn light/dark themes.
class OceanLearnApp extends StatelessWidget {
  const OceanLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeProvider, ThemeMode>(
      (p) => p.themeMode,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}
