import 'package:flutter_test/flutter_test.dart';
import 'package:payfair/models/transaction.dart';

void main() {
  group('Transaction Model Tests', () {
    test('Transaction should correctly identify debit/credit', () {
      final debitTx = Transaction(
        id: '1',
        title: 'Sent',
        subtitle: 'Payment to Taiwo',
        amount: 1000,
        type: TransactionType.sent,
        date: DateTime.now(),
      );
      final creditTx = Transaction(
        id: '2',
        title: 'Received',
        subtitle: 'From Emeka',
        amount: 1000,
        type: TransactionType.received,
        date: DateTime.now(),
      );

      expect(debitTx.isDebit, isTrue);
      expect(creditTx.isDebit, isFalse);
    });

    test('Transaction should format amount correctly for NGN', () {
      final tx = Transaction(
        id: '1',
        title: 'Test',
        subtitle: 'Small subt',
        amount: 1500.50,
        type: TransactionType.sent,
        date: DateTime.now(),
      );

      // Note: isDebit is true, so it should have a minus sign
      expect(tx.formattedAmount, contains('-₦1,500.50'));
    });

    test('Transaction should format date correctly', () {
      final date = DateTime(2024, 5, 20, 14, 30);
      final tx = Transaction(
        id: '1',
        title: 'Test',
        subtitle: 'Sub',
        amount: 100,
        type: TransactionType.received,
        date: date,
      );

      expect(tx.formattedDate, contains('May 20, 2024'));
    });

    test('Transaction typeIcon should return correct emoji', () {
      final txSent = Transaction(
          id: '1',
          title: 'T',
          subtitle: 'S',
          amount: 1,
          type: TransactionType.sent,
          date: DateTime.now());
      final txRec = Transaction(
          id: '2',
          title: 'T',
          subtitle: 'S',
          amount: 1,
          type: TransactionType.received,
          date: DateTime.now());
      final txAir = Transaction(
          id: '3',
          title: 'T',
          subtitle: 'S',
          amount: 1,
          type: TransactionType.airtime,
          date: DateTime.now());

      expect(txSent.typeIcon, equals('💸'));
      expect(txRec.typeIcon, equals('💰'));
      expect(txAir.typeIcon, equals('📱'));
    });
  });
}
