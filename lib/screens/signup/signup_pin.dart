import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import '../../theme/app_colors.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/wavy_background.dart';
import '../../models/user_profile.dart';
import '../../utils/toast_helper.dart';
import '../../utils/haptics.dart';

class SignupPinScreen extends StatefulWidget {
  const SignupPinScreen({super.key});

  @override
  State<SignupPinScreen> createState() => _SignupPinScreenState();
}

class _SignupPinScreenState extends State<SignupPinScreen> {
  final _auth = LocalAuthentication();
  String _pin = '';
  String _confirmPin = '';
  bool _confirming = false;
  bool _biometricsEnabled = false;
  bool _biometricsAvailable = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    try {
      final available = await _auth.canCheckBiometrics;
      if (mounted) setState(() => _biometricsAvailable = available);
    } catch (_) {}
  }

  void _onKeyTap(String digit) {
    HapticsHelper.light();
    setState(() {
      if (!_confirming) {
        if (_pin.length < 4) _pin += digit;
        if (_pin.length == 4) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) setState(() => _confirming = true);
          });
        }
      } else {
        if (_confirmPin.length < 4) _confirmPin += digit;
        if (_confirmPin.length == 4) _validatePin();
      }
    });
  }

  void _onDelete() {
    HapticsHelper.light();
    setState(() {
      if (_confirming && _confirmPin.isNotEmpty) {
        _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
      } else if (!_confirming && _pin.isNotEmpty) {
        _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  Future<void> _validatePin() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (_pin != _confirmPin) {
      HapticsHelper.error();
      ToastHelper.error('PINs no match! Try again 😅');
      setState(() {
        _confirmPin = '';
        _confirming = false;
        _pin = '';
      });
      return;
    }
    await UserPrefs.setLoggedIn(true);
    if (mounted) context.go('/signup/welcome');
  }

  Future<void> _toggleBiometrics(bool val) async {
    if (val) {
      try {
        final auth = await _auth.authenticate(
          localizedReason: 'Enable biometrics for Payfair',
          options: const AuthenticationOptions(biometricOnly: true),
        );
        if (auth) {
          HapticsHelper.success();
          await UserPrefs.setBiometrics(true);
          setState(() => _biometricsEnabled = true);
          ToastHelper.success('Biometrics enabled! 👆');
        }
      } catch (_) {
        ToastHelper.error('Biometrics not available on device');
      }
    } else {
      await UserPrefs.setBiometrics(false);
      setState(() => _biometricsEnabled = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _confirming ? _confirmPin : _pin;

    return Scaffold(
      body: WavyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _ProgressBar4(step: 4),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () {
                      if (_confirming) {
                        setState(() {
                          _confirming = false;
                          _confirmPin = '';
                        });
                      } else {
                        context.go('/signup/kyc');
                      }
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _confirming ? 'Confirm Your PIN 🔄' : 'Secure Your Wallet 🔒',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(duration: 500.ms),
                const SizedBox(height: 8),
                Text(
                  _confirming
                      ? 'Re-enter your 4-digit PIN to confirm'
                      : 'Set a 4-digit PIN for quick & safe access',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                // PIN dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < current.length;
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
                const SizedBox(height: 40),
                // Biometrics toggle
                if (_biometricsAvailable)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryCyan.withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fingerprint_rounded,
                          color: AppColors.primaryCyan,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Enable Biometrics',
                                style: GoogleFonts.inter(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Fingerprint / Face ID login',
                                style: GoogleFonts.inter(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _biometricsEnabled,
                          onChanged: _toggleBiometrics,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                const Spacer(),
                // Numpad
                _Numpad(onTap: _onKeyTap, onDelete: _onDelete),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Numpad extends StatelessWidget {
  final ValueChanged<String> onTap;
  final VoidCallback onDelete;

  const _Numpad({required this.onTap, required this.onDelete});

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

class _ProgressBar4 extends StatelessWidget {
  final int step;
  const _ProgressBar4({required this.step});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (i) {
            final active = i < step;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                height: 4,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.primaryCyan
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: AppColors.primaryCyan.withOpacity(0.4),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          'Step $step of 5',
          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textHint),
        ),
      ],
    );
  }
}
