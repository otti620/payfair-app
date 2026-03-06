import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/wavy_background.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _notifications = [
    _Notif(
      '💰 Money Received',
      'Taiwo sent you ₦15,000. Your balance has been updated.',
      '2h ago',
      AppColors.success,
    ),
    _Notif(
      '🎁 Cashback Credited',
      'You earned ₦50 cashback on your MTN airtime purchase!',
      '5h ago',
      AppColors.primaryCyan,
    ),
    _Notif(
      '🎂 Birthday Bonus!',
      'Happy Birthday! Extra 5% cashback on all transactions today!',
      '8h ago',
      AppColors.warning,
    ),
    _Notif(
      '💸 Transfer Sent',
      'You sent ₦9,999 to Emeka. ₦0 platform fee. Smart move! 🚀',
      '1d ago',
      AppColors.error,
    ),
    _Notif(
      '🔔 Low Balance Alert',
      'Your balance is below ₦5,000. Add money to keep moving fair!',
      '2d ago',
      AppColors.warning,
    ),
    _Notif(
      '🎉 Referral Bonus',
      'Emeka joined with your code! ₦300 credited to both of you.',
      '3d ago',
      AppColors.success,
    ),
    _Notif(
      '⚡ Payfair Update',
      'New feature: Bills payment is now live! Pay DSTV, PHED and more.',
      '5d ago',
      AppColors.accentPurple,
    ),
  ];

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
                      onPressed: () => context.go('/home'),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Notifications 🔔',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _notifications.length,
                  itemBuilder: (ctx, i) {
                    final n = _notifications[i];
                    return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: n.color.withOpacity(0.15),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(top: 5),
                                decoration: BoxDecoration(
                                  color: i < 2 ? n.color : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: i >= 2
                                      ? Border.all(
                                          color: AppColors.textHint,
                                          width: 1,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      n.title,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      n.body,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                n.time,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: (i * 70).ms)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.08);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notif {
  final String title;
  final String body;
  final String time;
  final Color color;

  const _Notif(this.title, this.body, this.time, this.color);
}
