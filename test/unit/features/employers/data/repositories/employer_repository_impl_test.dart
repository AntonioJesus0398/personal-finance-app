import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/employers/data/datasources/employer_datasource.dart';
import 'package:mis_finanzas/features/employers/data/repositories/employer_repository_impl.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';

class MockEmployerDataSource extends Mock implements EmployerDataSource {}

void main() {
  late MockEmployerDataSource mockDataSource;
  late EmployerRepositoryImpl repository;

  final createdAt = DateTime(2024);

  final testRow = EmployersTableData(
    id: 'emp-1',
    name: 'Acme Corp',
    createdAt: createdAt,
  );

  final testEntity = Employer(
    id: 'emp-1',
    name: 'Acme Corp',
    createdAt: createdAt,
  );

  setUp(() {
    mockDataSource = MockEmployerDataSource();
    repository = EmployerRepositoryImpl(mockDataSource);
    registerFallbackValue(testEntity);
    registerFallbackValue(const EmployersTableCompanion());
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
    test('calls datasource insert', () async {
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
      when(() => mockDataSource.deleteById('emp-1')).thenAnswer((_) async {});

      await repository.delete('emp-1');

      verify(() => mockDataSource.deleteById('emp-1')).called(1);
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
