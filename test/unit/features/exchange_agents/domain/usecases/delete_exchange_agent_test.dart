import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/usecases/delete_exchange_agent.dart';

class MockExchangeAgentRepository extends Mock
    implements ExchangeAgentRepository {}

void main() {
  late DeleteExchangeAgent useCase;
  late MockExchangeAgentRepository mockRepository;

  setUp(() {
    mockRepository = MockExchangeAgentRepository();
    useCase = DeleteExchangeAgent(mockRepository);
  });

  test('should call repository delete with the given id', () async {
    when(() => mockRepository.delete(any())).thenAnswer((_) async {});

    await useCase.execute('agent-1');

    verify(() => mockRepository.delete('agent-1')).called(1);
  });
}
