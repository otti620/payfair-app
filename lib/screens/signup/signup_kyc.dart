import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/wavy_background.dart';
import '../../utils/toast_helper.dart';
import '../../utils/haptics.dart';

class SignupKycScreen extends StatefulWidget {
  const SignupKycScreen({super.key});

  @override
  State<SignupKycScreen> createState() => _SignupKycScreenState();
}

class _SignupKycScreenState extends State<SignupKycScreen> {
  final _bvnCtrl = TextEditingController();
  final _ninCtrl = TextEditingController();
  bool _verifying = false;
  bool _bvnValid = false;
  bool _ninValid = false;

  @override
  void dispose() {
    _bvnCtrl.dispose();
    _ninCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_bvnCtrl.text.length != 11 || _ninCtrl.text.length != 11) {
      ToastHelper.error('BVN and NIN must be 11 digits each');
      HapticsHelper.error();
      return;
    }
    HapticsHelper.medium();
    setState(() => _verifying = true);
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _verifying = false);
    HapticsHelper.success();
    ToastHelper.success('Identity verified! Smart move 🚀');
    context.go('/signup/pin');
  }

  void _showWhyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Text('🔒 ', style: TextStyle(fontSize: 20)),
            Text(
              'Why do we need this?',
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'CBN regulations require BVN/NIN for financial services.\n\n'
          'Your data is encrypted, never sold, and only used for identity verification. '
          'No wahala, your privacy is safe with us! 🛡️',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it, Fair! ✅'),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _ProgressBar3(step: 3),
                const SizedBox(height: 16),
                IconButton(
                  onPressed: () => context.go('/signup/otp'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Let's Keep\nIt Safe 🛡️",
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -1,
                          height: 1.2,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _showWhyDialog,
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCyan.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.primaryCyan,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 600.ms),
                const SizedBox(height: 8),
                Text(
                  'CBN required for limits — we no share am 🤝',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 40),
                // BVN
                Text(
                  'BVN',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bvnCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 11,
                  onChanged: (v) => setState(() => _bvnValid = v.length == 11),
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    letterSpacing: 2,
                  ),
                  decoration: InputDecoration(
                    counterText: '${_bvnCtrl.text.length}/11',
                    hintText: 'Enter your 11-digit BVN',
                    suffixIcon: _bvnValid
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                          )
                        : null,
                  ),
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 20),
                // NIN
                Text(
                  'NIN',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ninCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 11,
                  onChanged: (v) => setState(() => _ninValid = v.length == 11),
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    letterSpacing: 2,
                  ),
                  decoration: InputDecoration(
                    counterText: '${_ninCtrl.text.length}/11',
                    hintText: 'Enter your 11-digit NIN',
                    suffixIcon: _ninValid
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                          )
                        : null,
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 48),
                _verifying
                    ? Center(
                        child: Column(
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primaryCyan,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Verifying your identity...',
                              style: GoogleFonts.inter(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : NeonButton(
                        label: 'Verify Identity',
                        icon: Icons.verified_user_rounded,
                        onPressed: _verify,
                      ).animate().fadeIn(delay: 500.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar3 extends StatelessWidget {
  final int step;
  const _ProgressBar3({required this.step});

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
