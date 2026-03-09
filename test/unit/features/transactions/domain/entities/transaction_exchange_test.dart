import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

void main() {
  group('Transaction exchange type', () {
    test('stores toCurrency and toAmount', () {
      final transaction = Transaction(
        id: '1',
        description: 'USD to CUP',
        amount: 100,
        currency: 'USD',
        type: TransactionType.exchange,
        toCurrency: 'CUP',
        toAmount: 24000,
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.toCurrency, 'CUP');
      expect(transaction.toAmount, 24000);
    });

    test('isExchange returns true for exchange type', () {
      final transaction = Transaction(
        id: '2',
        description: 'Exchange',
        amount: 50,
        currency: 'EUR',
        type: TransactionType.exchange,
        toCurrency: 'USD',
        toAmount: 55,
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.isExchange, true);
      expect(transaction.isIncome, false);
      expect(transaction.isExpense, false);
    });

    test('categoryId is null for exchange', () {
      final transaction = Transaction(
        id: '3',
        description: 'Exchange',
        amount: 100,
        currency: 'USD',
        type: TransactionType.exchange,
        toCurrency: 'CUP',
        toAmount: 24000,
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.categoryId, isNull);
    });

    test('copyWith preserves exchange fields when not overridden', () {
      final original = Transaction(
        id: '4',
        description: 'Exchange',
        amount: 100,
        currency: 'USD',
        type: TransactionType.exchange,
        toCurrency: 'CUP',
        toAmount: 24000,
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      final copy = original.copyWith(description: 'Updated exchange');

      expect(copy.toCurrency, 'CUP');
      expect(copy.toAmount, 24000);
    });

    test('income/expense transactions have null toCurrency and toAmount', () {
      final income = Transaction(
        id: '5',
        description: 'Salary',
        amount: 1000,
        type: TransactionType.income,
        categoryId: 'cat-salary',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(income.toCurrency, isNull);
      expect(income.toAmount, isNull);
      expect(income.isExchange, false);
    });
  });
}
