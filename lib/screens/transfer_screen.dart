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

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _loading = false;
  double _fee = 0;
  bool _showConfirm = false;
  final _formatter = NumberFormat('#,##0.00', 'en_NG');

  @override
  void initState() {
    super.initState();
    _amountCtrl.addListener(_updateFee);
  }

  void _updateFee() {
    final raw = _amountCtrl.text.replaceAll(',', '');
    final amount = double.tryParse(raw) ?? 0;
    setState(() {
      _fee = amount > 10000 ? 50 : 0;
    });
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _setAmount(double amount) {
    _amountCtrl.text = amount.toStringAsFixed(0);
    if (amount == 9999) {
      ToastHelper.success('Smart move! 🚀 Save ₦50 stamp duty!');
    }
    HapticsHelper.light();
  }

  Future<void> _send() async {
    if (!_showConfirm) {
      if (_phoneCtrl.text.length < 10) {
        ToastHelper.error('Enter a valid phone number');
        return;
      }
      if (_amountCtrl.text.isEmpty) {
        ToastHelper.error('Enter transfer amount');
        return;
      }
      setState(() => _showConfirm = true);
      return;
    }
    HapticsHelper.medium();
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
    HapticsHelper.success();
    // Show receipt
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;
    final tx = Transaction(
      id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      title: 'Sent to ${_phoneCtrl.text}',
      subtitle: _phoneCtrl.text,
      amount: amount,
      type: TransactionType.sent,
      date: DateTime.now(),
      recipientPhone: _phoneCtrl.text,
      note: _noteCtrl.text.isNotEmpty ? _noteCtrl.text : null,
    );
    ReceiptModal.show(context, tx);
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;

    return Scaffold(
      body: WavyBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _showConfirm
                          ? setState(() => _showConfirm = false)
                          : context.go('/home'),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      _showConfirm ? 'Confirm Transfer' : 'Send Money 💸',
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
                  child: _showConfirm
                      ? _buildConfirmView(amount)
                      : _buildInputView(amount),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: NeonButton(
                  label: _showConfirm ? 'Send Now 🚀' : 'Continue',
                  icon: _showConfirm
                      ? Icons.send_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: _loading ? null : _send,
                  loading: _loading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputView(double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _Label('Recipient Phone'),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 16),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_outline_rounded),
            hintText: '080X XXX XXXX',
          ),
        ).animate().fadeIn(duration: 400.ms),
        const SizedBox(height: 20),
        _Label('Amount (₦)'),
        const SizedBox(height: 8),
        TextField(
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          decoration: const InputDecoration(
            prefixText: '₦ ',
            prefixStyle: TextStyle(
              color: AppColors.primaryCyan,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            hintText: '0.00',
          ),
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 12),
        // Smart amount buttons
        Wrap(
          spacing: 8,
          children: [1000, 2000, 5000, 9999, 20000].map((v) {
            return GestureDetector(
              onTap: () => _setAmount(v.toDouble()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: v == 9999
                      ? AppColors.primaryCyan.withOpacity(0.2)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: v == 9999
                        ? AppColors.primaryCyan
                        : AppColors.surfaceVariant,
                    width: 1,
                  ),
                ),
                child: Text(
                  v == 9999
                      ? '₦9,999 ⭐'
                      : '₦${NumberFormat('#,##0').format(v)}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: v == 9999
                        ? AppColors.primaryCyan
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 20),
        _Label('Note (optional)'),
        const SizedBox(height: 8),
        TextField(
          controller: _noteCtrl,
          style: GoogleFonts.inter(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.note_alt_outlined),
            hintText: 'What is this for?',
          ),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 20),
        // Live fee preview
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _FeeRow('Platform Fee', '₦0 🎉', AppColors.success),
              const SizedBox(height: 8),
              _FeeRow(
                'Govt Stamp Duty',
                _fee > 0 ? '₦${_formatter.format(_fee)}' : '₦0 (under ₦10k)',
                _fee > 0 ? AppColors.warning : AppColors.success,
              ),
              const Divider(height: 20),
              _FeeRow(
                'Total',
                '₦${_formatter.format(amount + _fee)}',
                AppColors.textPrimary,
                bold: true,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 400.ms),
        if (_fee > 0) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _setAmount(9999),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primaryCyan.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.primaryCyan,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tip: Send ₦9,999 instead to save ₦50 stamp duty! Fair abi? 😉',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.primaryCyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildConfirmView(double amount) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primaryCyan.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Sending to',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _phoneCtrl.text,
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '₦${_formatter.format(amount)}',
                style: GoogleFonts.inter(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryCyan,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 12),
              if (_noteCtrl.text.isNotEmpty)
                Text(
                  _noteCtrl.text,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Platform fee',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₦0 🎉',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (_fee > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Stamp duty',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₦${_formatter.format(_fee)}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(begin: const Offset(0.95, 0.95)),
        const SizedBox(height: 16),
        Text(
          'Fair abi? ₦0 platform fee, always! 🤝',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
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

class _FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;
  const _FeeRow(this.label, this.value, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
