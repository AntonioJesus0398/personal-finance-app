import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/transactions/data/datasources/drift_transaction_datasource.dart';

void main() {
  late AppDatabase db;
  late DriftTransactionDataSource dataSource;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = DriftTransactionDataSource(db);
  });

  tearDown(() => db.close());

  TransactionsTableCompanion _companion({
    String id = 'tx-1',
    String description = 'Supermercado',
    double amount = 50.0,
    String type = 'expense',
    String categoryId = 'cat-food',
    DateTime? date,
  }) =>
      TransactionsTableCompanion.insert(
        id: id,
        description: description,
        amount: amount,
        type: type,
        categoryId: categoryId,
        date: date ?? DateTime(2024, 6, 15),
        createdAt: DateTime(2024, 6, 15),
        updatedAt: DateTime(2024, 6, 15),
      );

  group('getAll', () {
    test('returns empty list initially', () async {
      final rows = await dataSource.getAll();
      expect(rows, isEmpty);
    });

    test('returns inserted transactions ordered by date descending', () async {
      await dataSource.insert(_companion(
          id: 'tx-1', description: 'Old', date: DateTime(2024, 1, 1)));
      await dataSource.insert(_companion(
          id: 'tx-2', description: 'New', date: DateTime(2024, 6, 1)));

      final rows = await dataSource.getAll();
      expect(rows.length, 2);
      expect(rows.first.description, 'New');
      expect(rows.last.description, 'Old');
    });
  });

  group('getById', () {
    test('returns row when id exists', () async {
      await dataSource.insert(_companion(id: 'tx-1', description: 'Groceries'));
      final row = await dataSource.getById('tx-1');
      expect(row, isNotNull);
      expect(row!.description, 'Groceries');
    });

    test('returns null when id does not exist', () async {
      final row = await dataSource.getById('nonexistent');
      expect(row, isNull);
    });
  });

  group('getByCategory', () {
    test('returns only transactions matching the category', () async {
      await dataSource.insert(
          _companion(id: 'tx-1', categoryId: 'cat-food'));
      await dataSource.insert(
          _companion(id: 'tx-2', categoryId: 'cat-transport'));

      final rows = await dataSource.getByCategory('cat-food');
      expect(rows.length, 1);
      expect(rows.first.categoryId, 'cat-food');
    });

    test('returns empty list when no transactions match', () async {
      await dataSource.insert(_companion(id: 'tx-1', categoryId: 'cat-food'));
      final rows = await dataSource.getByCategory('cat-nonexistent');
      expect(rows, isEmpty);
    });
  });

  group('getByDateRange', () {
    test('returns transactions within the date range', () async {
      await dataSource.insert(
          _companion(id: 'tx-1', date: DateTime(2024, 3, 1)));
      await dataSource.insert(
          _companion(id: 'tx-2', date: DateTime(2024, 6, 1)));
      await dataSource.insert(
          _companion(id: 'tx-3', date: DateTime(2024, 9, 1)));

      final rows = await dataSource.getByDateRange(
        DateTime(2024, 2, 1),
        DateTime(2024, 7, 1),
      );

      expect(rows.length, 2);
      expect(rows.any((r) => r.id == 'tx-1'), isTrue);
      expect(rows.any((r) => r.id == 'tx-2'), isTrue);
    });

    test('excludes transactions outside the date range', () async {
      await dataSource.insert(
          _companion(id: 'tx-1', date: DateTime(2023, 12, 31)));

      final rows = await dataSource.getByDateRange(
        DateTime(2024, 1, 1),
        DateTime(2024, 12, 31),
      );

      expect(rows, isEmpty);
    });
  });

  group('updateRow', () {
    test('updates the description of an existing transaction', () async {
      await dataSource.insert(
          _companion(id: 'tx-1', description: 'Old description'));

      await dataSource.updateRow(TransactionsTableCompanion.insert(
        id: 'tx-1',
        description: 'New description',
        amount: 50.0,
        type: 'expense',
        categoryId: 'cat-food',
        date: DateTime(2024, 6, 15),
        createdAt: DateTime(2024, 6, 15),
        updatedAt: DateTime(2024, 6, 15),
      ));

      final row = await dataSource.getById('tx-1');
      expect(row!.description, 'New description');
    });
  });

  group('deleteById', () {
    test('removes the transaction from the database', () async {
      await dataSource.insert(_companion(id: 'tx-1'));
      await dataSource.deleteById('tx-1');
      final row = await dataSource.getById('tx-1');
      expect(row, isNull);
    });

    test('only removes the targeted transaction', () async {
      await dataSource.insert(_companion(id: 'tx-1'));
      await dataSource.insert(_companion(id: 'tx-2'));
      await dataSource.deleteById('tx-1');
      final rows = await dataSource.getAll();
      expect(rows.length, 1);
      expect(rows.first.id, 'tx-2');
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
