import 'package:drift/drift.dart';
import 'package:mis_finanzas/database/app_database.dart';

import 'transaction_datasource.dart';

/// Drift/SQLite implementation of [TransactionDataSource].
class DriftTransactionDataSource implements TransactionDataSource {
  final AppDatabase _db;

  DriftTransactionDataSource(this._db);

  @override
  Future<List<TransactionsTableData>> getAll() =>
      (_db.select(_db.transactionsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  @override
  Future<TransactionsTableData?> getById(String id) =>
      (_db.select(_db.transactionsTable)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  @override
  Future<List<TransactionsTableData>> getByCategory(String categoryId) =>
      (_db.select(_db.transactionsTable)
            ..where((t) => t.categoryId.equals(categoryId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  @override
  Future<List<TransactionsTableData>> getByDateRange(
      DateTime from, DateTime to) =>
      (_db.select(_db.transactionsTable)
            ..where((t) => t.date.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  @override
  Future<void> insert(TransactionsTableCompanion companion) =>
      _db.into(_db.transactionsTable).insert(companion);

  @override
  Future<void> updateRow(TransactionsTableCompanion companion) =>
      (_db.update(_db.transactionsTable)
            ..where((t) => t.id.equals(companion.id.value)))
          .write(companion);

  @override
  Future<void> deleteById(String id) =>
      (_db.delete(_db.transactionsTable)
            ..where((t) => t.id.equals(id)))
          .go();

  @override
  Stream<List<TransactionsTableData>> watchAll() =>
      (_db.select(_db.transactionsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();
}
