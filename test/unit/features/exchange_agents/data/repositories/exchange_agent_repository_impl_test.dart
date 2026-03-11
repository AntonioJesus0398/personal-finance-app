import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/exchange_agents/data/datasources/exchange_agent_datasource.dart';
import 'package:mis_finanzas/features/exchange_agents/data/repositories/exchange_agent_repository_impl.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';

class MockExchangeAgentDataSource extends Mock
    implements ExchangeAgentDataSource {}

void main() {
  late MockExchangeAgentDataSource mockDataSource;
  late ExchangeAgentRepositoryImpl repository;

  final createdAt = DateTime(2024);

  final testRow = ExchangeAgentsTableData(
    id: 'ag-1',
    name: 'Juan',
    phone: '555-1234',
    createdAt: createdAt,
  );

  final testEntity = ExchangeAgent(
    id: 'ag-1',
    name: 'Juan',
    phone: '555-1234',
    createdAt: createdAt,
  );

  setUp(() {
    mockDataSource = MockExchangeAgentDataSource();
    repository = ExchangeAgentRepositoryImpl(mockDataSource);
    registerFallbackValue(testEntity);
    registerFallbackValue(const ExchangeAgentsTableCompanion());
  });

  group('getAll', () {
    test('returns mapped entities from datasource', () async {
      when(() => mockDataSource.getAll()).thenAnswer((_) async => [testRow]);

      final result = await repository.getAll();

      expect(result, [testEntity]);
    });

    test('returns empty list when datasource is empty', () async {
      when(() => mockDataSource.getAll()).thenAnswer((_) async => []);

      final result = await repository.getAll();

      expect(result, isEmpty);
    });
  });

  group('create', () {
    test('calls datasource insert with insert companion', () async {
      when(() => mockDataSource.insert(any())).thenAnswer((_) async {});

      await repository.create(testEntity);

      verify(() => mockDataSource.insert(any())).called(1);
    });
  });

  group('update', () {
    test('calls datasource updateRow with update companion', () async {
      when(() => mockDataSource.updateRow(any())).thenAnswer((_) async {});

      await repository.update(testEntity);

      verify(() => mockDataSource.updateRow(any())).called(1);
    });
  });

  group('delete', () {
    test('calls datasource deleteById with the given id', () async {
      when(() => mockDataSource.deleteById('ag-1')).thenAnswer((_) async {});

      await repository.delete('ag-1');

      verify(() => mockDataSource.deleteById('ag-1')).called(1);
    });
  });

  group('watchAll', () {
    test('maps stream of rows to stream of entities', () async {
      when(() => mockDataSource.watchAll())
          .thenAnswer((_) => Stream.value([testRow]));

      final stream = repository.watchAll();

      await expectLater(stream, emits([testEntity]));
    });
  });
}
