import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/wavy_background.dart';
import '../widgets/receipt_modal.dart';
import '../widgets/confetti_overlay.dart';
import '../models/transaction.dart';
import '../models/user_profile.dart';
import '../utils/toast_helper.dart';
import '../utils/haptics.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  bool _balanceHidden = false;
  bool _confetti = false;
  final _formatter = NumberFormat('#,##0.00', 'en_NG');

  @override
  void initState() {
    super.initState();
    if (mockUser.isBirthday) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _confetti = true);
          ToastHelper.info('🎂 Happy Birthday Otti! Extra 5% cashback today!');
        }
      });
    }
  }

  void _handleNavTap(int index) {
    switch (index) {
      case 0:
        setState(() => _navIndex = 0);
      case 1:
        ToastHelper.info('QR Scanner coming soon! 📷');
      case 2:
        context.go('/transfer');
      case 3:
        context.go('/bills');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: ConfettiOverlay(
        show: _confetti,
        child: WavyBackground(
          child: SafeArea(
            child: RefreshIndicator(
              color: AppColors.primaryCyan,
              backgroundColor: AppColors.surface,
              onRefresh: () async {
                HapticsHelper.light();
                await Future.delayed(const Duration(seconds: 1));
                ToastHelper.success('Wallet synced! 💧');
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverToBoxAdapter(child: _buildBalanceCard()),
                  SliverToBoxAdapter(child: _buildQuickActions()),
                  SliverToBoxAdapter(child: _buildRecentHeader()),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _TransactionTile(tx: mockTransactions[i]),
                      childCount: mockTransactions.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: PayfairBottomNav(
        currentIndex: _navIndex,
        onTap: _handleNavTap,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi ${mockUser.firstName}! 👑',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
              Text(
                'Balance looking fair today 💪',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ).animate().fadeIn(delay: 200.ms),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.go('/notifications'),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryCyan.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.go('/profile'),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primaryCyan, AppColors.accentPurple],
                ),
              ),
              child: Center(
                child: Text(
                  mockUser.initials,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassCard(
        showGlow: true,
        borderRadius: 28,
        padding: const EdgeInsets.all(24),
        gradient: AppColors.balanceCardGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Total Balance',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    HapticsHelper.light();
                    setState(() => _balanceHidden = !_balanceHidden);
                  },
                  child: Icon(
                    _balanceHidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _balanceHidden
                  ? Text(
                      '₦ ••••••',
                      key: const ValueKey('hidden'),
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -1,
                      ),
                    )
                  : Text(
                      '₦${_formatter.format(mockUser.balance)}',
                      key: const ValueKey('visible'),
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -1,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              '≈ \$${(_formatter.format(mockUser.balance / 1600))} USD',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _BalanceStat(label: 'Sent', value: '₦14,999', icon: '💸'),
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.textHint.withOpacity(0.3),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                _BalanceStat(label: 'Received', value: '₦65,000', icon: '💰'),
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.textHint.withOpacity(0.3),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                _BalanceStat(label: 'Cashback', value: '₦125', icon: '🎁'),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(
        'Add Money',
        Icons.add_rounded,
        () => context.go('/add-money'),
      ),
      _QuickAction(
        'Transfer',
        Icons.send_rounded,
        () => context.go('/transfer'),
      ),
      _QuickAction(
        'Airtime',
        Icons.phone_android_rounded,
        () => context.go('/airtime'),
      ),
      _QuickAction(
        'Bills',
        Icons.receipt_long_rounded,
        () => context.go('/bills'),
      ),
      _QuickAction(
        'History',
        Icons.history_rounded,
        () => context.go('/history'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          child: Text(
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: actions.length,
            itemBuilder: (ctx, i) => actions[i].buildTile(context, i),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Row(
        children: [
          Text(
            'Recent Activity',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.go('/history'),
            child: Text(
              'See All →',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.primaryCyan,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  const _BalanceStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickAction(this.label, this.icon, this.onTap);

  Widget buildTile(BuildContext context, int index) {
    return GestureDetector(
      onTap: () {
        HapticsHelper.light();
        onTap();
      },
      child:
          Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primaryCyan.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: AppColors.primaryCyan, size: 24),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              )
              .animate(delay: (index * 80).ms)
              .fadeIn(duration: 400.ms)
              .slideX(begin: 0.3),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isDebit = tx.isDebit;
    return GestureDetector(
      onTap: () => ReceiptModal.show(context, tx),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primaryCyan.withOpacity(0.07),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (isDebit ? AppColors.error : AppColors.success)
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(tx.typeIcon, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    tx.formattedDate,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tx.formattedAmount,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDebit ? AppColors.error : AppColors.success,
                  ),
                ),
                if (tx.cashback != null)
                  Text(
                    '+₦${tx.cashback?.toStringAsFixed(0)} cashback',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
    );
  }
}
