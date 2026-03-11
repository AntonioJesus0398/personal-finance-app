import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';

class GetExchangeAgents extends UseCase<List<ExchangeAgent>, NoParams> {
  GetExchangeAgents(this._repository);
  final ExchangeAgentRepository _repository;

  @override
  Future<List<ExchangeAgent>> execute(NoParams params) =>
      _repository.getAll();
}
