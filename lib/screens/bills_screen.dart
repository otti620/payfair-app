import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/neon_button.dart';
import '../widgets/wavy_background.dart';
import '../models/transaction.dart';
import '../widgets/receipt_modal.dart';
import '../utils/toast_helper.dart';
import '../utils/haptics.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  String _category = 'TV & Cable';
  String _biller = 'DSTV';
  final _smartcardCtrl = TextEditingController();
  double _amount = 0;
  bool _loading = false;

  final _categories = {
    'TV & Cable': ['DSTV', 'GOtv', 'Startimes'],
    'Electricity': ['PHED', 'EEDC', 'IKEDC', 'AEDC'],
    'Internet': ['Spectranet', 'Swift', 'ipNX'],
    'Water': ['LWC', 'KW Water'],
  };

  @override
  void dispose() {
    _smartcardCtrl.dispose();
    super.dispose();
  }

  Future<void> _payBill() async {
    if (_smartcardCtrl.text.isEmpty) {
      ToastHelper.error('Enter smartcard / meter number');
      return;
    }
    if (_amount == 0) {
      ToastHelper.error('Select an amount');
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
      title: '$_biller Payment',
      subtitle: 'Ref: ${_smartcardCtrl.text}',
      amount: _amount,
      type: TransactionType.bills,
      date: DateTime.now(),
    );
    ToastHelper.success('$_biller paid! No wahala ✅');
    ReceiptModal.show(context, tx);
  }

  @override
  Widget build(BuildContext context) {
    final billers = _categories[_category] ?? [];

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
                      'Pay Bills 🧾',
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      // Category
                      _SLabel('Category'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.keys.map((cat) {
                          final active = cat == _category;
                          return GestureDetector(
                            onTap: () {
                              HapticsHelper.light();
                              setState(() {
                                _category = cat;
                                _biller = _categories[cat]!.first;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primaryCyan.withOpacity(0.2)
                                    : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: active
                                      ? AppColors.primaryCyan
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? AppColors.primaryCyan
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ).animate().fadeIn(duration: 500.ms),
                      const SizedBox(height: 20),
                      // Biller
                      _SLabel('Biller'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _biller,
                        items: billers
                            .map(
                              (b) => DropdownMenuItem(value: b, child: Text(b)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _biller = v!),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.business_rounded),
                        ),
                        dropdownColor: AppColors.surfaceElevated,
                        style: GoogleFonts.inter(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                      ).animate().fadeIn(delay: 100.ms),
                      const SizedBox(height: 20),
                      _SLabel('Smartcard / Meter Number'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _smartcardCtrl,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.inter(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.credit_card_rounded),
                          hintText: 'Enter number',
                        ),
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 20),
                      _SLabel('Amount'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [1000, 2000, 5000, 10000, 15000, 20000, 24500]
                            .map((v) {
                              final sel = _amount == v;
                              return GestureDetector(
                                onTap: () {
                                  HapticsHelper.light();
                                  setState(() => _amount = v.toDouble());
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? AppColors.primaryCyan.withOpacity(0.2)
                                        : AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: sel
                                          ? AppColors.primaryCyan
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    '₦${v >= 1000 ? '${v ~/ 1000}k' : v}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: sel
                                          ? AppColors.primaryCyan
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ).animate().fadeIn(delay: 300.ms),
                      const SizedBox(height: 32),
                      NeonButton(
                        label: 'Pay $_biller',
                        icon: Icons.payment_rounded,
                        onPressed: _loading ? null : _payBill,
                        loading: _loading,
                      ).animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);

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
