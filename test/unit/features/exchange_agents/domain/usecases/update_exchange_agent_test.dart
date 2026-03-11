import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/usecases/update_exchange_agent.dart';

class MockExchangeAgentRepository extends Mock
    implements ExchangeAgentRepository {}

void main() {
  late UpdateExchangeAgent useCase;
  late MockExchangeAgentRepository mockRepository;

  final testAgent = ExchangeAgent(
    id: '1',
    name: 'Juan Actualizado',
    phone: '555-9999',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockExchangeAgentRepository();
    useCase = UpdateExchangeAgent(mockRepository);
    registerFallbackValue(testAgent);
  });

  test('should call repository update with the given agent', () async {
    when(() => mockRepository.update(any())).thenAnswer((_) async {});

    await useCase.execute(testAgent);

    verify(() => mockRepository.update(testAgent)).called(1);
  });
}
