import 'package:mis_finanzas/database/app_database.dart';

/// Contract for the transaction data source.
/// Decouples the repository from any specific database implementation.
abstract class TransactionDataSource {
  Future<List<TransactionsTableData>> getAll();
  Future<TransactionsTableData?> getById(String id);
  Future<List<TransactionsTableData>> getByCategory(String categoryId);
  Future<List<TransactionsTableData>> getByDateRange(
      DateTime from, DateTime to);
  Future<void> insert(TransactionsTableCompanion companion);
  Future<void> updateRow(TransactionsTableCompanion companion);
  Future<void> deleteById(String id);
  Stream<List<TransactionsTableData>> watchAll();
}
