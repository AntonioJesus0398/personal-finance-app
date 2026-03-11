import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/employers/data/datasources/drift_employer_datasource.dart';

void main() {
  late AppDatabase db;
  late DriftEmployerDataSource dataSource;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = DriftEmployerDataSource(db);
  });

  tearDown(() => db.close());

  EmployersTableCompanion _companion({
    String id = 'emp-1',
    String name = 'Acme Corp',
  }) =>
      EmployersTableCompanion.insert(
        id: id,
        name: name,
        createdAt: DateTime(2024),
      );

  group('getAll', () {
    test('returns empty list initially', () async {
      final rows = await dataSource.getAll();
      expect(rows, isEmpty);
    });

    test('returns inserted employer', () async {
      await dataSource.insert(_companion());
      final rows = await dataSource.getAll();
      expect(rows.length, 1);
      expect(rows.first.name, 'Acme Corp');
    });
  });

  group('insert', () {
    test('adds multiple employers', () async {
      await dataSource.insert(_companion(id: 'emp-1', name: 'Acme'));
      await dataSource.insert(_companion(id: 'emp-2', name: 'Globex'));
      final rows = await dataSource.getAll();
      expect(rows.length, 2);
    });
  });

  group('updateRow', () {
    test('changes the name of an existing employer', () async {
      await dataSource.insert(_companion(id: 'emp-1', name: 'Old Name'));

      await dataSource.updateRow(
        EmployersTableCompanion.insert(
          id: 'emp-1',
          name: 'New Name',
          createdAt: DateTime(2024),
        ),
      );

      final rows = await dataSource.getAll();
      expect(rows.first.name, 'New Name');
    });
  });

  group('deleteById', () {
    test('removes the employer from the database', () async {
      await dataSource.insert(_companion(id: 'emp-1'));
      await dataSource.deleteById('emp-1');
      final rows = await dataSource.getAll();
      expect(rows, isEmpty);
    });

    test('only removes the targeted employer', () async {
      await dataSource.insert(_companion(id: 'emp-1', name: 'Keep'));
      await dataSource.insert(_companion(id: 'emp-2', name: 'Delete'));
      await dataSource.deleteById('emp-2');
      final rows = await dataSource.getAll();
      expect(rows.length, 1);
      expect(rows.first.id, 'emp-1');
    });
  });

  group('watchAll', () {
    test('emits updated list after insert', () async {
      expectLater(
        dataSource.watchAll(),
        emitsThrough(hasLength(1)),
      );
      await dataSource.insert(_companion());
    });
  });
}
