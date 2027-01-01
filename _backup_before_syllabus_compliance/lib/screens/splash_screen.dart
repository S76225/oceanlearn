import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'admin/admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'main_nav_screen.dart';

/// Animated Splash Screen (~2s) that routes directly to Home if logged in,
/// or Login if not authenticated.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final next =
        !auth.isLoggedIn
            ? const LoginScreen()
            : auth.isAdmin
            ? const AdminDashboardScreen()
            : const MainNavScreen();

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => next));
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            // Animated bottom waves
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 150,
              child: AnimatedBuilder(
                animation: _waveCtrl,
                builder:
                    (_, __) => Stack(
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, 150),
                          painter: WavePainter(
                            phase: _waveCtrl.value * 2 * math.pi,
                            color: AppColors.brightAqua.withValues(alpha: 0.22),
                          ),
                        ),
                        CustomPaint(
                          size: const Size(double.infinity, 150),
                          painter: WavePainter(
                            phase: _waveCtrl.value * 2 * math.pi + 1.8,
                            color: AppColors.turquoise.withValues(alpha: 0.18),
                            amplitude: 11,
                          ),
                        ),
                      ],
                    ),
              ),
            ),

            Center(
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
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppConstants.tagline,
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        AppConstants.sdgLabel,
                        style: TextStyle(
                          color: Colors.white,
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
                        strokeWidth: 2.5,
                        color: AppColors.lightMint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
