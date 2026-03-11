import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/error/exceptions.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/transactions/data/datasources/transaction_datasource.dart';
import 'package:mis_finanzas/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class MockTransactionDataSource extends Mock implements TransactionDataSource {}

void main() {
  late MockTransactionDataSource mockDataSource;
  late TransactionRepositoryImpl repository;

  final date = DateTime(2024, 5, 20);

  final testRow = TransactionsTableData(
    id: 'tx-1',
    description: 'Supermercado',
    amount: 75.5,
    type: 'expense',
    currency: 'USD',
    paymentMethod: 'cash',
    categoryId: 'cat-food',
    date: date,
    createdAt: date,
    updatedAt: date,
  );

  final testEntity = Transaction(
    id: 'tx-1',
    description: 'Supermercado',
    amount: 75.5,
    type: TransactionType.expense,
    categoryId: 'cat-food',
    date: date,
    createdAt: date,
    updatedAt: date,
  );

  setUp(() {
    mockDataSource = MockTransactionDataSource();
    repository = TransactionRepositoryImpl(mockDataSource);
    registerFallbackValue(testEntity);
    registerFallbackValue(TransactionsTableCompanion.insert(
      id: '',
      description: '',
      amount: 0,
      type: 'expense',
      categoryId: '',
      date: date,
      createdAt: date,
      updatedAt: date,
    ));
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

  group('getById', () {
    test('returns mapped entity when found', () async {
      when(() => mockDataSource.getById('tx-1'))
          .thenAnswer((_) async => testRow);

      final result = await repository.getById('tx-1');

      expect(result, testEntity);
    });

    test('throws NotFoundException when not found', () async {
      when(() => mockDataSource.getById('missing'))
          .thenAnswer((_) async => null);

      expect(
        () => repository.getById('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('getByCategory', () {
    test('returns mapped entities filtered by category', () async {
      when(() => mockDataSource.getByCategory('cat-food'))
          .thenAnswer((_) async => [testRow]);

      final result = await repository.getByCategory('cat-food');

      expect(result, [testEntity]);
    });
  });

  group('getByDateRange', () {
    test('delegates date range to datasource and maps result', () async {
      final from = DateTime(2024, 1, 1);
      final to = DateTime(2024, 12, 31);
      when(() => mockDataSource.getByDateRange(from, to))
          .thenAnswer((_) async => [testRow]);

      final result = await repository.getByDateRange(from, to);

      expect(result, [testEntity]);
      verify(() => mockDataSource.getByDateRange(from, to)).called(1);
    });
  });

  group('create', () {
    test('calls datasource insert', () async {
      when(() => mockDataSource.insert(any())).thenAnswer((_) async {});

      await repository.create(testEntity);

      verify(() => mockDataSource.insert(any())).called(1);
    });
  });

  group('update', () {
    test('calls datasource updateRow', () async {
      when(() => mockDataSource.updateRow(any())).thenAnswer((_) async {});

      await repository.update(testEntity);

      verify(() => mockDataSource.updateRow(any())).called(1);
    });
  });

  group('delete', () {
    test('calls datasource deleteById with the given id', () async {
      when(() => mockDataSource.deleteById('tx-1')).thenAnswer((_) async {});

      await repository.delete('tx-1');

      verify(() => mockDataSource.deleteById('tx-1')).called(1);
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
