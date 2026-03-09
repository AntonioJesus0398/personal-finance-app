import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

void main() {
  group('Transaction paymentMethod', () {
    test('defaults to cash when not specified', () {
      final transaction = Transaction(
        id: '1',
        description: 'Test',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.paymentMethod, PaymentMethod.cash);
    });

    test('stores and returns digital payment method', () {
      final transaction = Transaction(
        id: '2',
        description: 'Online payment',
        amount: 50,
        type: TransactionType.expense,
        paymentMethod: PaymentMethod.digital,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.paymentMethod, PaymentMethod.digital);
    });

    test('copyWith preserves paymentMethod when not overridden', () {
      final original = Transaction(
        id: '3',
        description: 'Test',
        amount: 200,
        type: TransactionType.income,
        paymentMethod: PaymentMethod.digital,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      final copy = original.copyWith(description: 'Updated');

      expect(copy.paymentMethod, PaymentMethod.digital);
    });

    test('copyWith updates paymentMethod when provided', () {
      final original = Transaction(
        id: '4',
        description: 'Test',
        amount: 100,
        type: TransactionType.expense,
        paymentMethod: PaymentMethod.cash,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      final updated = original.copyWith(paymentMethod: PaymentMethod.digital);

      expect(updated.paymentMethod, PaymentMethod.digital);
    });

    test('PaymentMethod enum has exactly cash and digital values', () {
      expect(PaymentMethod.values, [PaymentMethod.cash, PaymentMethod.digital]);
    });
  });
}
