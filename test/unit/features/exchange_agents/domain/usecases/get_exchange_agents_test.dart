import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/usecases/get_exchange_agents.dart';

class MockExchangeAgentRepository extends Mock
    implements ExchangeAgentRepository {}

void main() {
  late GetExchangeAgents useCase;
  late MockExchangeAgentRepository mockRepository;

  final testAgents = [
    ExchangeAgent(id: '1', name: 'Juan', createdAt: DateTime(2024)),
    ExchangeAgent(id: '2', name: 'María', phone: '555-0000', createdAt: DateTime(2024)),
  ];

  setUp(() {
    mockRepository = MockExchangeAgentRepository();
    useCase = GetExchangeAgents(mockRepository);
  });

  test('should return list of agents from repository', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => testAgents);

    final result = await useCase.execute(const NoParams());

    expect(result, testAgents);
    verify(() => mockRepository.getAll()).called(1);
  });

  test('should return empty list when no agents exist', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);

    final result = await useCase.execute(const NoParams());

    expect(result, isEmpty);
  });
}
