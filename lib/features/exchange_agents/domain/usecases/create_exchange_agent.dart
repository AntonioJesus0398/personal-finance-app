import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';

class CreateExchangeAgent extends UseCase<void, ExchangeAgent> {
  CreateExchangeAgent(this._repository);
  final ExchangeAgentRepository _repository;

  @override
  Future<void> execute(ExchangeAgent params) => _repository.create(params);
}
