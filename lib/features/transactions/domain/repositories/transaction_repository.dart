import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

/// Contract for transaction data access.
/// Implementations can use any data source (SQLite, PostgreSQL, Firebase, etc.).
abstract class TransactionRepository {
  /// Returns all transactions ordered by date descending.
  Future<List<Transaction>> getAll();

  /// Returns a single transaction by [id]. Throws [NotFoundException] if not found.
  Future<Transaction> getById(String id);

  /// Returns transactions filtered by [categoryId].
  Future<List<Transaction>> getByCategory(String categoryId);

  /// Returns transactions within the given date range (inclusive).
  Future<List<Transaction>> getByDateRange(DateTime from, DateTime to);

  /// Persists a new [transaction].
  Future<void> create(Transaction transaction);

  /// Updates an existing [transaction].
  Future<void> update(Transaction transaction);

  /// Deletes the transaction with the given [id].
  Future<void> delete(String id);

  /// Watches all transactions, emitting a new list on every change.
  Stream<List<Transaction>> watchAll();
}
