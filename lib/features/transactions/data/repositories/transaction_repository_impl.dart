import 'package:mis_finanzas/core/error/exceptions.dart';
import 'package:mis_finanzas/features/transactions/data/datasources/transaction_datasource.dart';
import 'package:mis_finanzas/features/transactions/data/models/transaction_model.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionDataSource _dataSource;

  TransactionRepositoryImpl(this._dataSource);

  @override
  Future<List<Transaction>> getAll() async {
    final rows = await _dataSource.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<Transaction> getById(String id) async {
    final row = await _dataSource.getById(id);
    if (row == null) throw NotFoundException('Transaction $id not found');
    return row.toEntity();
  }

  @override
  Future<List<Transaction>> getByCategory(String categoryId) async {
    final rows = await _dataSource.getByCategory(categoryId);
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<Transaction>> getByDateRange(DateTime from, DateTime to) async {
    final rows = await _dataSource.getByDateRange(from, to);
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<void> create(Transaction transaction) =>
      _dataSource.insert(transaction.toCompanion());

  @override
  Future<void> update(Transaction transaction) =>
      _dataSource.updateRow(transaction.toCompanion());

  @override
  Future<void> delete(String id) => _dataSource.deleteById(id);

  @override
  Stream<List<Transaction>> watchAll() =>
      _dataSource.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());
}
