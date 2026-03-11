import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/categories/data/datasources/drift_category_datasource.dart';

void main() {
  late AppDatabase db;
  late DriftCategoryDataSource dataSource;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = DriftCategoryDataSource(db);
  });

  tearDown(() => db.close());

  CategoriesTableCompanion _companion({
    String id = 'cat-test',
    String name = 'Test',
    String type = 'expense',
    int colorValue = 0xFF000000,
    String icon = 'star',
  }) =>
      CategoriesTableCompanion.insert(
        id: id,
        name: name,
        type: type,
        colorValue: colorValue,
        icon: icon,
        createdAt: DateTime(2024),
      );

  group('getAll', () {
    test('returns seeded default categories on first run', () async {
      final rows = await dataSource.getAll();
      expect(rows, isNotEmpty);
      expect(rows.any((r) => r.id == 'cat-food'), isTrue);
      expect(rows.any((r) => r.id == 'cat-salary'), isTrue);
    });
  });

  group('getById', () {
    test('returns row when id exists', () async {
      final row = await dataSource.getById('cat-food');
      expect(row, isNotNull);
      expect(row!.name, 'Alimentación');
    });

    test('returns null when id does not exist', () async {
      final row = await dataSource.getById('cat-nonexistent');
      expect(row, isNull);
    });
  });

  group('getByType', () {
    test('returns only expense categories', () async {
      final rows = await dataSource.getByType('expense');
      expect(rows.every((r) => r.type == 'expense'), isTrue);
    });

    test('returns only income categories', () async {
      final rows = await dataSource.getByType('income');
      expect(rows.every((r) => r.type == 'income'), isTrue);
    });
  });

  group('insert', () {
    test('adds a new category and is retrievable via getAll', () async {
      final before = await dataSource.getAll();
      await dataSource.insert(_companion(id: 'cat-new', name: 'Nueva'));
      final after = await dataSource.getAll();

      expect(after.length, before.length + 1);
      expect(after.any((r) => r.id == 'cat-new'), isTrue);
    });
  });

  group('updateRow', () {
    test('changes the name of an existing category', () async {
      await dataSource.insert(_companion(id: 'cat-upd', name: 'Original'));
      await dataSource.updateRow(_companion(id: 'cat-upd', name: 'Actualizada'));

      final row = await dataSource.getById('cat-upd');
      expect(row!.name, 'Actualizada');
    });
  });

  group('deleteById', () {
    test('removes the category from the database', () async {
      await dataSource.insert(_companion(id: 'cat-del'));
      await dataSource.deleteById('cat-del');

      final row = await dataSource.getById('cat-del');
      expect(row, isNull);
    });
  });

  group('watchAll', () {
    test('emits current rows and updates on insert', () async {
      final initial = await dataSource.getAll();

      expectLater(
        dataSource.watchAll(),
        emitsThrough(hasLength(initial.length + 1)),
      );

      await dataSource.insert(_companion(id: 'cat-watch', name: 'Watch'));
    });
  });
}
