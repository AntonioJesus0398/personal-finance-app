import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/transactions/data/models/transaction_model.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

void main() {
  final date = DateTime(2024, 5, 20);
  final createdAt = DateTime(2024, 5, 20, 10, 0);
  final updatedAt = DateTime(2024, 5, 20, 12, 0);

  TransactionsTableData baseRow({
    String type = 'expense',
    String paymentMethod = 'cash',
    String categoryId = 'cat-food',
    String? notes,
    String? toCurrency,
    double? toAmount,
    String? employerId,
    String? agentId,
  }) =>
      TransactionsTableData(
        id: 'tx-1',
        description: 'Supermercado',
        amount: 75.5,
        type: type,
        currency: 'USD',
        paymentMethod: paymentMethod,
        categoryId: categoryId,
        date: date,
        notes: notes,
        toCurrency: toCurrency,
        toAmount: toAmount,
        employerId: employerId,
        agentId: agentId,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  group('TransactionModelMapper (toEntity) — type parsing', () {
    test('parses "expense" type', () {
      final entity = baseRow(type: 'expense').toEntity();
      expect(entity.type, TransactionType.expense);
    });

    test('parses "income" type', () {
      final entity = baseRow(type: 'income').toEntity();
      expect(entity.type, TransactionType.income);
    });

    test('parses "exchange" type', () {
      final entity = baseRow(type: 'exchange').toEntity();
      expect(entity.type, TransactionType.exchange);
    });

    test('defaults unknown type to expense', () {
      final entity = baseRow(type: 'other').toEntity();
      expect(entity.type, TransactionType.expense);
    });
  });

  group('TransactionModelMapper (toEntity) — payment method', () {
    test('parses "digital" payment method', () {
      final entity = baseRow(paymentMethod: 'digital').toEntity();
      expect(entity.paymentMethod, PaymentMethod.digital);
    });

    test('defaults non-digital to cash', () {
      final entity = baseRow(paymentMethod: 'cash').toEntity();
      expect(entity.paymentMethod, PaymentMethod.cash);
    });
  });

  group('TransactionModelMapper (toEntity) — categoryId', () {
    test('returns null when categoryId is empty string', () {
      final entity = baseRow(categoryId: '').toEntity();
      expect(entity.categoryId, isNull);
    });

    test('preserves non-empty categoryId', () {
      final entity = baseRow(categoryId: 'cat-food').toEntity();
      expect(entity.categoryId, 'cat-food');
    });
  });

  group('TransactionModelMapper (toEntity) — optional fields', () {
    test('maps null optional fields as null', () {
      final entity = baseRow().toEntity();
      expect(entity.notes, isNull);
      expect(entity.toCurrency, isNull);
      expect(entity.toAmount, isNull);
      expect(entity.employerId, isNull);
      expect(entity.agentId, isNull);
    });

    test('maps all optional fields when present', () {
      final entity = baseRow(
        notes: 'some notes',
        toCurrency: 'EUR',
        toAmount: 70.0,
        employerId: 'emp-1',
        agentId: 'ag-1',
      ).toEntity();

      expect(entity.notes, 'some notes');
      expect(entity.toCurrency, 'EUR');
      expect(entity.toAmount, 70.0);
      expect(entity.employerId, 'emp-1');
      expect(entity.agentId, 'ag-1');
    });
  });

  group('TransactionEntityMapper (toCompanion) — type serialization', () {
    Transaction baseTransaction({
      TransactionType type = TransactionType.expense,
      PaymentMethod paymentMethod = PaymentMethod.cash,
    }) =>
        Transaction(
          id: 'tx-1',
          description: 'Supermercado',
          amount: 75.5,
          type: type,
          paymentMethod: paymentMethod,
          categoryId: 'cat-food',
          date: date,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

    test('serializes expense as "expense"', () {
      final companion =
          baseTransaction(type: TransactionType.expense).toCompanion();
      expect(companion.type.value, 'expense');
    });

    test('serializes income as "income"', () {
      final companion =
          baseTransaction(type: TransactionType.income).toCompanion();
      expect(companion.type.value, 'income');
    });

    test('serializes exchange as "exchange"', () {
      final companion =
          baseTransaction(type: TransactionType.exchange).toCompanion();
      expect(companion.type.value, 'exchange');
    });

    test('serializes digital payment method', () {
      final companion =
          baseTransaction(paymentMethod: PaymentMethod.digital).toCompanion();
      expect(companion.paymentMethod.value, 'digital');
    });

    test('serializes cash payment method', () {
      final companion =
          baseTransaction(paymentMethod: PaymentMethod.cash).toCompanion();
      expect(companion.paymentMethod.value, 'cash');
    });

    test('stores empty string for null categoryId', () {
      final tx = Transaction(
        id: 'tx-2',
        description: 'Cambio',
        amount: 100.0,
        type: TransactionType.exchange,
        categoryId: null,
        date: date,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final companion = tx.toCompanion();

      expect(companion.categoryId.value, '');
    });
  });
}
