import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../models/user_profile.dart';
import '../widgets/wavy_background.dart';
import '../widgets/confetti_overlay.dart';
import '../theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowCtrl;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _redirect();
    _checkBirthday();
  }

  void _checkBirthday() {
    if (mockUser.isBirthday) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _showConfetti = true);
      });
    }
  }

  Future<void> _redirect() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final loggedIn = await UserPrefs.isLoggedIn();
    if (loggedIn) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConfettiOverlay(
        show: _showConfetti,
        child: WavyBackground(
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                // Logo
                AnimatedBuilder(
                      animation: _glowCtrl,
                      builder: (ctx, _) {
                        return Container(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              // Neon glow logo
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Glow halo
                                  Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryCyan
                                              .withOpacity(
                                                0.15 + _glowCtrl.value * 0.2,
                                              ),
                                          blurRadius: 60 + _glowCtrl.value * 30,
                                          spreadRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryCyan,
                                          AppColors.accentPurple,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryCyan
                                              .withOpacity(
                                                0.4 + _glowCtrl.value * 0.3,
                                              ),
                                          blurRadius: 24,
                                          spreadRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Text(
                                        '₦',
                                        style: TextStyle(
                                          fontSize: 52,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              // App name
                              ShaderMask(
                                shaderCallback: (bounds) => AppColors
                                    .cyanPurpleGradient
                                    .createShader(bounds),
                                child: Text(
                                  'Payfair',
                                  style: GoogleFonts.inter(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: -2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
                    .animate()
                    .scale(
                      begin: const Offset(0.8, 0.8),
                      duration: 800.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(duration: 600.ms),
                const SizedBox(height: 16),
                // Tagline
                Text(
                      'Fair Money. No Wahala.',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 700.ms)
                    .slideY(begin: 0.3),
                if (mockUser.isBirthday) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.4),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      '🎂 Happy Birthday Otti! Extra 5% cashback today!',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ).animate().fadeIn(delay: 800.ms).scale(),
                ],
                const Spacer(flex: 2),
                // Loading indicator
                Column(
                  children: [
                    SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            color: AppColors.primaryCyan,
                            strokeWidth: 2.5,
                            backgroundColor: AppColors.primaryCyan.withOpacity(
                              0.15,
                            ),
                          ),
                        )
                        .animate(onPlay: (c) => c.repeat())
                        .rotate(duration: 1200.ms),
                    const SizedBox(height: 12),
                    Text(
                      'Loading your wallet...',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 1200.ms),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
