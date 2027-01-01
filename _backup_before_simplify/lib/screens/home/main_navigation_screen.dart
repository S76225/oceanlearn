import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../aquarium/aquarium_screen.dart';
import '../authentication/login_screen.dart';
import '../challenges/challenges_screen.dart';
import '../learning/learn_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Main 5-destination navigation shell using IndexedStack to preserve tab state.
/// The center Virtual Aquarium destination is visually elevated as OceanLearn's signature feature.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _bound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_bound) {
      _bound = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _initializeUserData(),
      );
    }
  }

  Future<void> _initializeUserData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    final userProv = context.read<UserProvider>();
    final progressProv = context.read<ProgressProvider>();
    final learningProv = context.read<LearningProvider>();
    final speciesProv = context.read<SpeciesProvider>();
    final quizProv = context.read<QuizProvider>();
    final challengeProv = context.read<ChallengeProvider>();
    final leaderboardProv = context.read<LeaderboardProvider>();

    await Future.wait([
      userProv.loadProfile(
        user.uid,
        fallbackName: user.displayName,
        fallbackEmail: user.email,
      ),
      progressProv.bindUser(user.uid),
      learningProv.loadLessons(),
      speciesProv.loadSpecies(),
      quizProv.loadQuestions(),
      challengeProv.loadChallenges(),
    ]);
    challengeProv.bindUser(user.uid);
    leaderboardProv.listen(weekly: false);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Trigger celebration popups when newly unlocked.
    if (progress.pendingAquariumPopup != null) {
      final creature = progress.pendingAquariumPopup!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        progress.consumeAquariumPopup();
        showAquariumUnlockedDialog(context, creature);
      });
    } else if (progress.pendingBadgePopup != null) {
      final badge = progress.pendingBadgePopup!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        progress.consumeBadgePopup();
        showBadgeUnlockedDialog(context, badge);
      });
    }

    final screens = [
      HomeScreen(onNavigateTab: _switchTab),
      const LearnScreen(),
      const AquariumScreen(),
      const ChallengesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.deepOceanNavy.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.subtleBorder,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  selected: _currentIndex == 0,
                  onTap: () => _switchTab(0),
                ),
                _NavItem(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book_rounded,
                  label: 'Learn',
                  selected: _currentIndex == 1,
                  onTap: () => _switchTab(1),
                ),
                // Visually prominent Virtual Aquarium signature tab
                GestureDetector(
                  onTap: () => _switchTab(2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient:
                          _currentIndex == 2
                              ? AppColors.heroGradient
                              : AppColors.mintGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brightAqua.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.water_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Aquarium',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.eco_outlined,
                  activeIcon: Icons.eco_rounded,
                  label: 'Challenges',
                  selected: _currentIndex == 3,
                  onTap: () => _switchTab(3),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  selected: _currentIndex == 4,
                  onTap: () => _switchTab(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color =
        selected
            ? (isDark ? AppColors.brightAqua : AppColors.oceanBlue)
            : (isDark ? AppColors.darkMutedText : AppColors.mutedText);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
