import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';
import '../widgets/wavy_background.dart';
import '../models/transaction.dart';
import '../widgets/receipt_modal.dart';
import '../utils/toast_helper.dart';
import '../utils/haptics.dart';

class AirtimeScreen extends StatefulWidget {
  const AirtimeScreen({super.key});

  @override
  State<AirtimeScreen> createState() => _AirtimeScreenState();
}

class _AirtimeScreenState extends State<AirtimeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _network = 'MTN';
  final _phoneCtrl = TextEditingController();
  double _amount = 0;
  bool _loading = false;
  final _formatter = NumberFormat('#,##0', 'en_NG');

  final _networks = ['MTN', 'Airtel', 'Glo', '9mobile'];
  final _quickAmounts = [100, 200, 500, 1000, 2000, 5000];
  final _dataBundles = [
    _DataBundle('500MB', '3 days', 200, 10),
    _DataBundle('1GB', '7 days', 350, 17),
    _DataBundle('2GB', '14 days', 600, 30),
    _DataBundle('5GB', '30 days', 1200, 60),
    _DataBundle('10GB', '30 days', 2000, 100),
    _DataBundle('Unlimited', '30 days', 8000, 400),
  ];

  double get _cashback => _amount * 0.05;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _buy({String? bundleLabel}) async {
    if (_phoneCtrl.text.length < 10) {
      ToastHelper.error('Enter a valid phone number');
      return;
    }
    if (_amount == 0) {
      ToastHelper.error('Select or enter an amount');
      return;
    }
    HapticsHelper.medium();
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
    HapticsHelper.success();
    final tx = Transaction(
      id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      title: bundleLabel != null
          ? '$_network Data – $bundleLabel'
          : '$_network Airtime',
      subtitle:
          '${_phoneCtrl.text} · Cashback: ₦${_cashback.toStringAsFixed(0)}',
      amount: _amount,
      type: bundleLabel != null
          ? TransactionType.data
          : TransactionType.airtime,
      date: DateTime.now(),
      cashback: _cashback,
    );
    ToastHelper.success(
      'Recharge successful! ₦${_cashback.toStringAsFixed(0)} cashback incoming 🎁',
    );
    ReceiptModal.show(context, tx);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WavyBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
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
                      'Buy Airtime & Data 📱',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // Tab bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TabBar(
                    controller: _tabCtrl,
                    indicator: BoxDecoration(
                      color: AppColors.primaryCyan,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    labelColor: Colors.black,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    tabs: const [
                      Tab(text: 'Airtime'),
                      Tab(text: 'Data'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [_buildAirtimeTab(), _buildDataTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAirtimeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNetworkPicker(),
          const SizedBox(height: 20),
          _buildPhoneField(),
          const SizedBox(height: 20),
          _Label('Amount'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickAmounts.map((v) {
              final selected = _amount == v;
              return GestureDetector(
                onTap: () {
                  HapticsHelper.light();
                  setState(() => _amount = v.toDouble());
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryCyan.withOpacity(0.2)
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryCyan
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '₦${_formatter.format(v)}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.primaryCyan
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ).animate().fadeIn(delay: 200.ms),
          if (_amount > 0) ...[
            const SizedBox(height: 16),
            _CashbackPreview(amount: _amount, cashback: _cashback),
          ],
          const SizedBox(height: 24),
          NeonButton(
            label: 'Buy Airtime',
            icon: Icons.phone_android_rounded,
            onPressed: _loading ? null : () => _buy(),
            loading: _loading,
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDataTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildNetworkPicker(),
          const SizedBox(height: 16),
          _buildPhoneField(),
          const SizedBox(height: 20),
          ..._dataBundles.asMap().entries.map((entry) {
            final b = entry.value;
            return _DataBundleTile(
              bundle: b,
              onTap: () {
                HapticsHelper.light();
                setState(() => _amount = b.price.toDouble());
                _buy(bundleLabel: '${b.size} – ${b.validity}');
              },
            ).animate(delay: (entry.key * 60).ms).fadeIn().slideY(begin: 0.1);
          }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildNetworkPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Network'),
        const SizedBox(height: 10),
        Row(
          children: _networks.map((n) {
            final selected = _network == n;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticsHelper.light();
                  setState(() => _network = n);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: n != _networks.last ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryCyan.withOpacity(0.2)
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryCyan
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      n,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppColors.primaryCyan
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Phone Number'),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 16),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.phone_outlined),
            hintText: '080X XXX XXXX',
          ),
        ),
      ],
    );
  }
}

class _DataBundle {
  final String size;
  final String validity;
  final int price;
  final int cashback;
  const _DataBundle(this.size, this.validity, this.price, this.cashback);
}

class _DataBundleTile extends StatelessWidget {
  final _DataBundle bundle;
  final VoidCallback onTap;
  const _DataBundleTile({required this.bundle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.primaryCyan.withOpacity(0.12),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.wifi_rounded,
                color: AppColors.primaryCyan,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bundle.size,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    bundle.validity,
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
                  '₦${bundle.price}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '+₦${bundle.cashback} cashback',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CashbackPreview extends StatelessWidget {
  final double amount;
  final double cashback;
  const _CashbackPreview({required this.amount, required this.cashback});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You\'ll get ₦${cashback.toStringAsFixed(0)} cashback!',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '5% on every purchase. Fair abi? 😉',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.success.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}
