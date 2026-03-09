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
      type: type == 'income' ? TransactionType.income : TransactionType.expense,
      paymentMethod: paymentMethod == 'digital'
          ? PaymentMethod.digital
          : PaymentMethod.cash,
      categoryId: categoryId,
      date: date,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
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
      type: type == TransactionType.income ? 'income' : 'expense',
      categoryId: categoryId,
      date: date,
      notes: Value(notes),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
