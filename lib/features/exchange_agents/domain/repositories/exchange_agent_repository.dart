import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';

abstract class ExchangeAgentRepository {
  Stream<List<ExchangeAgent>> watchAll();
  Future<List<ExchangeAgent>> getAll();
  Future<void> create(ExchangeAgent agent);
  Future<void> update(ExchangeAgent agent);
  Future<void> delete(String id);
}
