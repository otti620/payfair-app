import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import '../theme/app_colors.dart';
import '../widgets/neon_button.dart';
import '../widgets/wavy_background.dart';
import '../models/user_profile.dart';
import '../utils/toast_helper.dart';
import '../utils/haptics.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = LocalAuthentication();
  String _pin = '';
  int _failCount = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    final enabled = await UserPrefs.biometricsEnabled();
    if (!enabled || !mounted) return;
    try {
      final success = await _auth.authenticate(
        localizedReason: 'Authenticate to access Payfair',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (success && mounted) {
        await UserPrefs.setLoggedIn(true);
        HapticsHelper.success();
        ToastHelper.success('Welcome back! 👋');
        context.go('/home');
      }
    } catch (_) {}
  }

  void _onKeyTap(String digit) {
    HapticsHelper.light();
    setState(() {
      if (_pin.length < 4) _pin += digit;
      if (_pin.length == 4) _submitPin();
    });
  }

  void _onDelete() {
    HapticsHelper.light();
    if (_pin.isNotEmpty)
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submitPin() async {
    // Mock: correct PIN is "1234"
    if (_pin == '1234') {
      await UserPrefs.setLoggedIn(true);
      HapticsHelper.success();
      ToastHelper.success('Welcome back Otti! 👑');
      if (mounted) context.go('/home');
    } else {
      HapticsHelper.error();
      _failCount++;
      if (_failCount >= 3) {
        _showResetDialog();
      } else {
        ToastHelper.error('Wrong PIN. ${3 - _failCount} tries left');
        setState(() => _pin = '');
      }
    }
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Too Many Tries 😅',
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'You entered the wrong PIN 3 times.\nReset your PIN via OTP?',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _pin = '';
                _failCount = 0;
              });
            },
            child: const Text('Try Again'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/signup/otp');
            },
            child: const Text('Reset PIN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WavyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo
                ShaderMask(
                  shaderCallback: (b) =>
                      AppColors.cyanPurpleGradient.createShader(b),
                  child: Text(
                    'Payfair',
                    style: GoogleFonts.inter(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms),
                const SizedBox(height: 8),
                Text(
                  'Welcome back 👋',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 48),
                Text(
                  'Enter your PIN',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 28),
                // PIN dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < _pin.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled
                            ? AppColors.primaryCyan
                            : Colors.transparent,
                        border: Border.all(
                          color: filled
                              ? AppColors.primaryCyan
                              : AppColors.textHint,
                          width: 2,
                        ),
                        boxShadow: filled
                            ? [
                                BoxShadow(
                                  color: AppColors.primaryCyan.withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => context.go('/signup/otp'),
                  child: Text(
                    'Forgot PIN?',
                    style: GoogleFonts.inter(
                      color: AppColors.primaryCyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                // Biometrics shortcut
                GestureDetector(
                  onTap: _tryBiometrics,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryCyan.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      color: AppColors.primaryCyan,
                      size: 36,
                    ),
                  ),
                ).animate().scale(
                  delay: 500.ms,
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                ),
                const SizedBox(height: 8),
                Text(
                  'Use biometrics',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 20),
                // Numpad
                _LoginNumpad(onTap: _onKeyTap, onDelete: _onDelete),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => context.go('/signup/phone'),
                  child: Text(
                    'Create new account',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginNumpad extends StatelessWidget {
  final ValueChanged<String> onTap;
  final VoidCallback onDelete;

  const _LoginNumpad({required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      children: keys.map((k) {
        if (k.isEmpty) return const SizedBox();
        return InkWell(
          onTap: () {
            if (k == '⌫') {
              onDelete();
            } else {
              onTap(k);
            }
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: AppColors.primaryCyan.withOpacity(0.15),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                k,
                style: GoogleFonts.inter(
                  fontSize: k == '⌫' ? 20 : 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
