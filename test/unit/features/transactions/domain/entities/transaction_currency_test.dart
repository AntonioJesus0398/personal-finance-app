import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

void main() {
  group('Transaction currency', () {
    test('defaults to USD when no currency is specified', () {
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

      expect(transaction.currency, kDefaultCurrency);
      expect(transaction.currencySymbol, '\$');
    });

    test('stores and returns the specified currency code', () {
      final transaction = Transaction(
        id: '2',
        description: 'Euro payment',
        amount: 50,
        currency: 'EUR',
        type: TransactionType.expense,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      expect(transaction.currency, 'EUR');
      expect(transaction.currencySymbol, '€');
    });

    test('copyWith preserves currency when not overridden', () {
      final original = Transaction(
        id: '3',
        description: 'Test',
        amount: 200,
        currency: 'COP',
        type: TransactionType.income,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      final copy = original.copyWith(description: 'Updated');

      expect(copy.currency, 'COP');
    });

    test('copyWith updates currency when provided', () {
      final original = Transaction(
        id: '4',
        description: 'Test',
        amount: 100,
        currency: 'USD',
        type: TransactionType.expense,
        categoryId: 'cat-1',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );

      final updated = original.copyWith(currency: 'CUP');

      expect(updated.currency, 'CUP');
      expect(updated.currencySymbol, '\$');
    });

    test('symbolFor returns code itself for unknown currency', () {
      expect(symbolFor('XYZ'), 'XYZ');
    });
  });
}
