import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/exchange_agents/data/datasources/exchange_agent_datasource.dart';

class DriftExchangeAgentDataSource implements ExchangeAgentDataSource {
  DriftExchangeAgentDataSource(this._db);
  final AppDatabase _db;

  @override
  Stream<List<ExchangeAgentsTableData>> watchAll() =>
      _db.select(_db.exchangeAgentsTable).watch();

  @override
  Future<List<ExchangeAgentsTableData>> getAll() =>
      _db.select(_db.exchangeAgentsTable).get();

  @override
  Future<void> insert(ExchangeAgentsTableCompanion data) =>
      _db.into(_db.exchangeAgentsTable).insert(data);

  @override
  Future<void> updateRow(ExchangeAgentsTableCompanion data) =>
      (_db.update(_db.exchangeAgentsTable)
            ..where((t) => t.id.equals(data.id.value)))
          .write(data);

  @override
  Future<void> deleteById(String id) =>
      (_db.delete(_db.exchangeAgentsTable)..where((t) => t.id.equals(id)))
          .go();
}
