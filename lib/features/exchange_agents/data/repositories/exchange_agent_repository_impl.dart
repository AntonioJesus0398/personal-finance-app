import 'package:mis_finanzas/features/exchange_agents/data/datasources/exchange_agent_datasource.dart';
import 'package:mis_finanzas/features/exchange_agents/data/models/exchange_agent_model.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';

class ExchangeAgentRepositoryImpl implements ExchangeAgentRepository {
  ExchangeAgentRepositoryImpl(this._dataSource);
  final ExchangeAgentDataSource _dataSource;

  @override
  Stream<List<ExchangeAgent>> watchAll() =>
      _dataSource.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Future<List<ExchangeAgent>> getAll() async {
    final rows = await _dataSource.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<void> create(ExchangeAgent agent) =>
      _dataSource.insert(agent.toCompanion());

  @override
  Future<void> update(ExchangeAgent agent) =>
      _dataSource.updateRow(agent.toUpdateCompanion());

  @override
  Future<void> delete(String id) => _dataSource.deleteById(id);
}
