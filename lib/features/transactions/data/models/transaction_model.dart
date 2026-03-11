import 'package:drift/drift.dart' show Value;
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

/// Data Transfer Object that maps between the Drift row and the domain entity.
extension TransactionModelMapper on TransactionsTableData {
  Transaction toEntity() {
    return Transaction(
      id: id,
      description: description,
      amount: amount,
      currency: currency,
      type: _parseType(type),
      paymentMethod:
          paymentMethod == 'digital' ? PaymentMethod.digital : PaymentMethod.cash,
      categoryId: categoryId.isEmpty ? null : categoryId,
      date: date,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      toCurrency: toCurrency,
      toAmount: toAmount,
      employerId: employerId,
      agentId: agentId,
    );
  }

  static TransactionType _parseType(String raw) {
    switch (raw) {
      case 'income':
        return TransactionType.income;
      case 'exchange':
        return TransactionType.exchange;
      default:
        return TransactionType.expense;
    }
  }
}

extension TransactionEntityMapper on Transaction {
  TransactionsTableCompanion toCompanion() {
    return TransactionsTableCompanion.insert(
      id: id,
      description: description,
      amount: amount,
      currency: Value(currency),
      paymentMethod:
          Value(paymentMethod == PaymentMethod.digital ? 'digital' : 'cash'),
      type: _typeToString(type),
      categoryId: categoryId ?? '',
      date: date,
      notes: Value(notes),
      createdAt: createdAt,
      updatedAt: updatedAt,
      toCurrency: Value(toCurrency),
      toAmount: Value(toAmount),
      employerId: Value(employerId),
      agentId: Value(agentId),
    );
  }

  static String _typeToString(TransactionType t) {
    switch (t) {
      case TransactionType.income:
        return 'income';
      case TransactionType.exchange:
        return 'exchange';
      default:
        return 'expense';
    }
  }
}
