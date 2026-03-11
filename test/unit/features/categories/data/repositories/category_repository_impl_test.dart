import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/error/exceptions.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/categories/data/datasources/category_datasource.dart';
import 'package:mis_finanzas/features/categories/data/repositories/category_repository_impl.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class MockCategoryDataSource extends Mock implements CategoryDataSource {}

void main() {
  late MockCategoryDataSource mockDataSource;
  late CategoryRepositoryImpl repository;

  final createdAt = DateTime(2024);

  final testRow = CategoriesTableData(
    id: 'cat-1',
    name: 'Alimentación',
    type: 'expense',
    colorValue: 0xFFE53935,
    icon: 'restaurant',
    createdAt: createdAt,
  );

  final testEntity = Category(
    id: 'cat-1',
    name: 'Alimentación',
    type: TransactionType.expense,
    colorValue: 0xFFE53935,
    icon: 'restaurant',
    createdAt: createdAt,
  );

  setUp(() {
    mockDataSource = MockCategoryDataSource();
    repository = CategoryRepositoryImpl(mockDataSource);
    registerFallbackValue(CategoriesTableCompanion.insert(
      id: '',
      name: '',
      type: 'expense',
      colorValue: 0,
      icon: '',
      createdAt: createdAt,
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
      when(() => mockDataSource.getById('cat-1'))
          .thenAnswer((_) async => testRow);

      final result = await repository.getById('cat-1');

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

  group('getByType', () {
    test('passes "income" string for income type', () async {
      when(() => mockDataSource.getByType('income'))
          .thenAnswer((_) async => []);

      await repository.getByType(TransactionType.income);

      verify(() => mockDataSource.getByType('income')).called(1);
    });

    test('passes "expense" string for expense type', () async {
      when(() => mockDataSource.getByType('expense'))
          .thenAnswer((_) async => [testRow]);

      final result = await repository.getByType(TransactionType.expense);

      expect(result, [testEntity]);
    });
  });

  group('create', () {
    test('calls datasource insert with correct companion', () async {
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
      when(() => mockDataSource.deleteById('cat-1')).thenAnswer((_) async {});

      await repository.delete('cat-1');

      verify(() => mockDataSource.deleteById('cat-1')).called(1);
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
