import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/neon_button.dart';
import '../widgets/wavy_background.dart';
import '../utils/haptics.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;
  bool _userInteracted = false;

  @override
  void initState() {
    super.initState();
    _startAutoAdvance();
  }

  void _startAutoAdvance() {
    Future.delayed(const Duration(milliseconds: 4500), () {
      if (!mounted || _userInteracted) return;
      if (_currentPage < 2) {
        _controller.nextPage(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
        _startAutoAdvance();
      }
    });
  }

  Future<bool> _onWillPop() async {
    if (_currentPage > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  final _slides = const [
    _SlideData(
      emoji: '🤝',
      title: 'Welcome to Payfair!',
      subtitle: 'Fair money moves, no hidden fees,\nno wahala guaranteed.',
      hype: 'Join thousands saving ₦ on transfers daily 🚀',
    ),
    _SlideData(
      emoji: '📱',
      title: 'Send with Just a Phone Number',
      subtitle:
          'Instant P2P – share your Payfair number,\ncollect sharp! No bank stress.',
      hype: 'Fast as a text message 💨',
    ),
    _SlideData(
      emoji: '🎁',
      title: 'Airtime, Data & Bills with Real Cashback',
      subtitle: 'Buy MTN/Glo, pay PHED/DSTV,\nget ₦ back every time. Fair abi?',
      hype: 'Save more than ₦50 duty on ₦9,999 sends 😉',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: WavyBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Skip button
                if (_currentPage < 3)
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextButton(
                        onPressed: _handleSkip,
                        child: Text(
                          'Skip →',
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                // Pages
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: 4,
                    onPageChanged: (i) {
                      HapticsHelper.selection();
                      setState(() {
                        _currentPage = i;
                        if (i > 0) _userInteracted = true;
                      });
                    },
                    itemBuilder: (ctx, i) {
                      if (i < 3) {
                        return _SlidePage(data: _slides[i]);
                      }
                      return _FinalSlide(
                        onSignUp: () async {
                          await UserPrefs.setOnboardingComplete();
                          if (context.mounted) context.go('/signup/phone');
                        },
                        onLogin: () async {
                          await UserPrefs.setOnboardingComplete();
                          if (context.mounted) context.go('/login');
                        },
                      );
                    },
                  ),
                ),
                // Dot indicators
                if (_currentPage < 3)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primaryCyan
                                : AppColors.textHint,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryCyan.withOpacity(
                                        0.5,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleSkip() {
    HapticsHelper.light();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Skip Onboarding?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Finish the tour and get ₦200 welcome airtime. Skip now?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue Tour'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await UserPrefs.setOnboardingComplete();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }
}

class _SlideData {
  final String emoji;
  final String title;
  final String subtitle;
  final String hype;
  const _SlideData({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.hype,
  });
}

class _SlidePage extends StatelessWidget {
  final _SlideData data;
  const _SlidePage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(data.emoji, style: const TextStyle(fontSize: 80))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.12, 1.12),
                duration: 1800.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 40),
          Text(
                data.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 16),
          Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .slideY(begin: 0.2),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryCyan.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              data.hype,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.primaryCyan,
                fontWeight: FontWeight.w600,
              ),
            ),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }
}

class _FinalSlide extends StatelessWidget {
  final VoidCallback onSignUp;
  final VoidCallback onLogin;
  const _FinalSlide({required this.onSignUp, required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.cyanPurpleGradient.createShader(b),
            child: const Text('🚀', style: TextStyle(fontSize: 80)),
          ),
          const SizedBox(height: 32),
          Text(
                'Ready to Go Fair?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -1,
                ),
              )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 12),
          Text(
            'Join the fair money revolution 💜',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 48),
          NeonButton(
            label: 'Sign Up — It\'s Free 🎉',
            onPressed: onSignUp,
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
          const SizedBox(height: 14),
          NeonButton(
            label: 'Log In',
            onPressed: onLogin,
            outlined: true,
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          const SizedBox(height: 24),
          Text(
            'By tapping, you agree to our fair terms & conditions',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textHint),
          ).animate().fadeIn(delay: 600.ms),
        ],
      ),
    );
  }
}
