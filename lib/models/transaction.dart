import 'package:intl/intl.dart';

enum TransactionType { sent, received, airtime, data, bills, addMoney }

class Transaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String? recipientPhone;
  final String? note;
  final double? cashback;
  final bool isSuccess;

  const Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.date,
    this.recipientPhone,
    this.note,
    this.cashback,
    this.isSuccess = true,
  });

  bool get isDebit =>
      type == TransactionType.sent ||
      type == TransactionType.airtime ||
      type == TransactionType.data ||
      type == TransactionType.bills;

  String get formattedAmount {
    final formatter = NumberFormat('#,##0.00', 'en_NG');
    return '${isDebit ? '-' : '+'}₦${formatter.format(amount)}';
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today, ${DateFormat('hh:mm a').format(date)}';
    if (diff.inDays == 1)
      return 'Yesterday, ${DateFormat('hh:mm a').format(date)}';
    return DateFormat('d MMM yyyy, hh:mm a').format(date);
  }

  String get typeIcon {
    switch (type) {
      case TransactionType.sent:
        return '💸';
      case TransactionType.received:
        return '💰';
      case TransactionType.airtime:
        return '📱';
      case TransactionType.data:
        return '🌐';
      case TransactionType.bills:
        return '🧾';
      case TransactionType.addMoney:
        return '➕';
    }
  }
}

// Mock transactions
final List<Transaction> mockTransactions = [
  Transaction(
    id: 'txn001',
    title: 'Sent to Emeka',
    subtitle: '0803 456 7890',
    amount: 9999,
    type: TransactionType.sent,
    date: DateTime.now().subtract(const Duration(hours: 2)),
    recipientPhone: '09034567890',
    note: 'For food 🍛',
  ),
  Transaction(
    id: 'txn002',
    title: 'MTN Airtime',
    subtitle: '0803 456 7890 · Cashback: ₦50',
    amount: 1000,
    type: TransactionType.airtime,
    date: DateTime.now().subtract(const Duration(hours: 5)),
    cashback: 50,
  ),
  Transaction(
    id: 'txn003',
    title: 'Received from Taiwo',
    subtitle: '0901 234 5678',
    amount: 15000,
    type: TransactionType.received,
    date: DateTime.now().subtract(const Duration(days: 1)),
    recipientPhone: '09012345678',
    note: 'Party money 🎉',
  ),
  Transaction(
    id: 'txn004',
    title: 'DSTV Subscription',
    subtitle: 'Premium Bouquet',
    amount: 24500,
    type: TransactionType.bills,
    date: DateTime.now().subtract(const Duration(days: 2)),
  ),
  Transaction(
    id: 'txn005',
    title: 'Added Money',
    subtitle: 'Bank Transfer · Zenith Bank',
    amount: 50000,
    type: TransactionType.addMoney,
    date: DateTime.now().subtract(const Duration(days: 3)),
  ),
  Transaction(
    id: 'txn006',
    title: 'Glo Data Bundle',
    subtitle: '5GB Monthly · Cashback: ₦75',
    amount: 1500,
    type: TransactionType.data,
    date: DateTime.now().subtract(const Duration(days: 4)),
    cashback: 75,
  ),
  Transaction(
    id: 'txn007',
    title: 'Sent to Ngozi',
    subtitle: '0705 678 9012',
    amount: 5000,
    type: TransactionType.sent,
    date: DateTime.now().subtract(const Duration(days: 5)),
    recipientPhone: '07056789012',
    note: 'Owe you from last week',
  ),
];
