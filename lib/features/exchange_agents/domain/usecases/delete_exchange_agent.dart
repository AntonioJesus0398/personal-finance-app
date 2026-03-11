import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';

class DeleteExchangeAgent extends UseCase<void, String> {
  DeleteExchangeAgent(this._repository);
  final ExchangeAgentRepository _repository;

  @override
  Future<void> execute(String params) => _repository.delete(params);
}
