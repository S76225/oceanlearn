import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'activities_screen.dart';
import 'aquarium_screen.dart';
import 'home_screen.dart';
import 'learning_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

/// Main bottom navigation shell preserving the 5-tab OceanLearn design
/// with the prominent Virtual Aquarium center button.
class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final uid = auth.uid;
    if (uid == null) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    await Future.wait([
      auth.loadProfile(),
      context.read<ContentProvider>().loadAll(),
      context.read<ProgressProvider>().loadForUser(uid),
    ]);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Show unlock celebration popup if the user unlocked a new aquarium animal
    if (progress.newlyUnlockedCreature != null) {
      final creature = progress.newlyUnlockedCreature!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        progress.clearUnlockPopup();
        showUnlockDialog(context, creature);
      });
    }

    final screens = [
      HomeScreen(onNavigateTab: _switchTab),
      const LearningScreen(),
      const AquariumScreen(),
      const ActivitiesScreen(),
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
              blurRadius: 18,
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
                _NavButton(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  selected: _currentIndex == 0,
                  onTap: () => _switchTab(0),
                ),
                _NavButton(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book_rounded,
                  label: 'Learn',
                  selected: _currentIndex == 1,
                  onTap: () => _switchTab(1),
                ),
                // Signature Virtual Aquarium tab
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
                _NavButton(
                  icon: Icons.eco_outlined,
                  activeIcon: Icons.eco_rounded,
                  label: 'Act',
                  selected: _currentIndex == 3,
                  onTap: () => _switchTab(3),
                ),
                _NavButton(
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

class _NavButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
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
