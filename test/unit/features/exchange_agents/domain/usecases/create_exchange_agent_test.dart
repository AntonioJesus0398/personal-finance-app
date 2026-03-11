import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/usecases/create_exchange_agent.dart';

class MockExchangeAgentRepository extends Mock
    implements ExchangeAgentRepository {}

void main() {
  late CreateExchangeAgent useCase;
  late MockExchangeAgentRepository mockRepository;

  final testAgent = ExchangeAgent(
    id: '1',
    name: 'Juan',
    phone: '555-1234',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockExchangeAgentRepository();
    useCase = CreateExchangeAgent(mockRepository);
    registerFallbackValue(testAgent);
  });

  test('should call repository create with the given agent', () async {
    when(() => mockRepository.create(any())).thenAnswer((_) async {});

    await useCase.execute(testAgent);

    verify(() => mockRepository.create(testAgent)).called(1);
  });
}
