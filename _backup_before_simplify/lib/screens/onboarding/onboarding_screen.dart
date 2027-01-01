import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../authentication/login_screen.dart';

/// Three-page full-bleed marine onboarding flow persisted with SharedPreferences.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  static const _pages = [
    (
      image: AppAssets.onboardingExplore,
      badge: 'DISCOVER',
      title: 'Explore Our Ocean',
      description:
          'Discover marine ecosystems and fascinating underwater species across Malaysia and the globe.',
    ),
    (
      image: AppAssets.onboardingLearn,
      badge: 'GAMIFIED LEARNING',
      title: 'Learn and Earn',
      description:
          'Complete interactive lessons and quizzes to earn points, badges, and unlock marine animals in your Virtual Aquarium.',
    ),
    (
      image: AppAssets.onboardingProtect,
      badge: 'SDG 14 ACTION',
      title: 'Protect Our Planet',
      description:
          'Take real-world conservation challenges, track your eco-impact, and inspire positive change.',
    ),
  ];

  Future<void> _finish() async {
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _next() {
    if (_pageIndex < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.deepOceanNavy,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _pageIndex = i),
            itemBuilder: (_, i) {
              final page = _pages[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  OceanImage(imageUrl: page.image, fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33032B43),
                          Color(0x66032B43),
                          Color(0xF2032B43),
                        ],
                        stops: [0.0, 0.45, 0.85],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Skip button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.25),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),

          // Bottom content panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 0, 26, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.turquoise.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.turquoise.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            _pages[_pageIndex].badge,
                            style: const TextStyle(
                              color: AppColors.lightMint,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          child: Column(
                            key: ValueKey(_pageIndex),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pages[_pageIndex].title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _pages[_pageIndex].description,
                                style: const TextStyle(
                                  color: AppColors.lightMint,
                                  fontSize: 15.5,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),

                        // Indicators
                        Row(
                          children: [
                            for (int i = 0; i < _pages.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                margin: const EdgeInsets.only(right: 8),
                                height: 8,
                                width: _pageIndex == i ? 28 : 8,
                                decoration: BoxDecoration(
                                  color:
                                      _pageIndex == i
                                          ? AppColors.coralOrange
                                          : Colors.white.withValues(
                                            alpha: 0.35,
                                          ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            const Spacer(),
                            Text(
                              '${_pageIndex + 1} / ${_pages.length}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: _next,
                          icon: Icon(
                            isLast
                                ? Icons.rocket_launch_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                          label: Text(isLast ? 'Get Started' : 'Next'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
