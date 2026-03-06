import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/wavy_background.dart';
import '../utils/haptics.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _msgCtrl = TextEditingController();
  final List<_Message> _msgs = [
    _Message(
      'Hey! 👋 Welcome to Payfair Support. How can we help you today?',
      false,
    ),
    _Message('Quick replies: Tap an option below ⬇️', false),
  ];

  final _quickReplies = [
    'Fee question?',
    'Transfer stuck?',
    'Airtime not received?',
    'Cashback?',
    'Account limit?',
  ];

  void _sendQuick(String msg) {
    HapticsHelper.light();
    _addMessage(msg, true);
    Future.delayed(const Duration(seconds: 1), () {
      _addMessage(
        'Got it! Our team will help you with "$msg" right away. No wahala, we gat you! 💜',
        false,
      );
    });
  }

  void _sendMsg() {
    if (_msgCtrl.text.trim().isEmpty) return;
    final t = _msgCtrl.text.trim();
    _msgCtrl.clear();
    _addMessage(t, true);
    HapticsHelper.light();
    Future.delayed(const Duration(seconds: 1), () {
      _addMessage(
        'Thanks for reaching out! We\'ll get back to you shortly 🙏',
        false,
      );
    });
  }

  void _addMessage(String text, bool isSelf) {
    if (mounted) setState(() => _msgs.add(_Message(text, isSelf)));
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WavyBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/profile'),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryCyan,
                            AppColors.accentPurple,
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Text('🤖', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payfair Support',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Online · avg reply 2min',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Chat
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: _msgs.length,
                  itemBuilder: (ctx, i) {
                    final m = _msgs[i];
                    return Align(
                      alignment: m.isSelf
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72,
                        ),
                        decoration: BoxDecoration(
                          color: m.isSelf
                              ? AppColors.primaryCyan
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(m.isSelf ? 18 : 4),
                            bottomRight: Radius.circular(m.isSelf ? 4 : 18),
                          ),
                        ),
                        child: Text(
                          m.text,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: m.isSelf
                                ? Colors.black
                                : AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
                    );
                  },
                ),
              ),
              // Quick replies
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _quickReplies.map((q) {
                    return GestureDetector(
                      onTap: () => _sendQuick(q),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primaryCyan.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          q,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.primaryCyan,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              // Input
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        style: GoogleFonts.inter(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Type your message...',
                        ),
                        onSubmitted: (_) => _sendMsg(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _sendMsg,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primaryCyan,
                              AppColors.primaryDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppColors.cyanGlow,
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message {
  final String text;
  final bool isSelf;
  const _Message(this.text, this.isSelf);
}
