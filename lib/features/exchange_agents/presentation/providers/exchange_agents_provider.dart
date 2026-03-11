import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/injection.dart';

final exchangeAgentsStreamProvider = StreamProvider<List<ExchangeAgent>>((ref) {
  return ref.watch(exchangeAgentRepositoryProvider).watchAll();
});

class ExchangeAgentsNotifier extends AsyncNotifier<List<ExchangeAgent>> {
  @override
  Future<List<ExchangeAgent>> build() async {
    return ref.read(getExchangeAgentsProvider).execute(const NoParams());
  }

  Future<void> create(ExchangeAgent agent) async {
    await ref.read(createExchangeAgentProvider).execute(agent);
    ref.invalidateSelf();
  }

  Future<void> edit(ExchangeAgent agent) async {
    await ref.read(updateExchangeAgentProvider).execute(agent);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(deleteExchangeAgentProvider).execute(id);
    ref.invalidateSelf();
  }
}

final exchangeAgentsNotifierProvider =
    AsyncNotifierProvider<ExchangeAgentsNotifier, List<ExchangeAgent>>(
        ExchangeAgentsNotifier.new);
