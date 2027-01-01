import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../authentication/login_screen.dart';
import '../home/main_navigation_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Animated OceanLearn Splash Screen (~2s) with custom logo, waves, bubbles,
/// and graceful Firebase state routing (never stuck indefinitely).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _waveController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  late final AnimationController _introController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _routeAfterDelay();
  }

  Future<void> _routeAfterDelay() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    Widget next;
    if (!auth.onboardingDone) {
      next = const OnboardingScreen();
    } else if (auth.isAuthenticated) {
      next = const MainNavigationScreen();
    } else {
      next = const LoginScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder:
            (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initError = context.watch<AuthProvider>().initError;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.oceanBlue,
              Color(0xFF044E78),
              AppColors.deepOceanNavy,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle floating bubbles
            AnimatedBuilder(
              animation: _waveController,
              builder:
                  (_, __) => CustomPaint(
                    size: Size.infinite,
                    painter: _SplashBubblePainter(_waveController.value),
                  ),
            ),

            // Animated bottom waves
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 150,
              child: AnimatedBuilder(
                animation: _waveController,
                builder:
                    (_, __) => Stack(
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, 150),
                          painter: WavePainter(
                            phase: _waveController.value * 2 * math.pi,
                            color: AppColors.brightAqua.withValues(alpha: 0.22),
                            amplitude: 16,
                          ),
                        ),
                        CustomPaint(
                          size: const Size(double.infinity, 150),
                          painter: WavePainter(
                            phase: _waveController.value * 2 * math.pi + 1.8,
                            color: AppColors.turquoise.withValues(alpha: 0.18),
                            amplitude: 12,
                          ),
                        ),
                      ],
                    ),
              ),
            ),

            // Centered Brand Lockup
            Center(
              child: FadeTransition(
                opacity: _introController,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.88, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _introController,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const OceanLogo(size: 98),
                        const SizedBox(height: 22),
                        const Text(
                          AppConstants.appName,
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          AppConstants.tagline,
                          style: TextStyle(
                            color: AppColors.lightMint,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Text(
                            AppConstants.sdgLabel,
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            color: AppColors.lightMint,
                          ),
                        ),
                        if (initError != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Offline fallback active: Firebase unavailable.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashBubblePainter extends CustomPainter {
  final double progress;
  _SplashBubblePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.14);
    const bubbles = [
      (0.12, 0.8, 7.0),
      (0.28, 0.4, 10.0),
      (0.45, 0.9, 5.0),
      (0.68, 0.6, 12.0),
      (0.84, 0.3, 8.0),
      (0.92, 0.75, 6.0),
      (0.18, 0.2, 5.0),
      (0.56, 0.25, 9.0),
    ];

    for (final b in bubbles) {
      final x =
          b.$1 * size.width + math.sin(progress * 2 * math.pi + b.$2 * 5) * 12;
      final yOffset = (b.$2 - progress) % 1.0;
      final y = yOffset * size.height;
      canvas.drawCircle(Offset(x, y), b.$3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBubblePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
