import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/exchange_agents/data/datasources/drift_exchange_agent_datasource.dart';

void main() {
  late AppDatabase db;
  late DriftExchangeAgentDataSource dataSource;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = DriftExchangeAgentDataSource(db);
  });

  tearDown(() => db.close());

  ExchangeAgentsTableCompanion _companion({
    String id = 'ag-1',
    String name = 'Juan',
    String? phone,
  }) =>
      ExchangeAgentsTableCompanion.insert(
        id: id,
        name: name,
        phone: Value(phone),
        createdAt: DateTime(2024),
      );

  group('getAll', () {
    test('returns empty list initially', () async {
      final rows = await dataSource.getAll();
      expect(rows, isEmpty);
    });

    test('returns inserted agent', () async {
      await dataSource.insert(_companion(name: 'Juan'));
      final rows = await dataSource.getAll();
      expect(rows.length, 1);
      expect(rows.first.name, 'Juan');
    });
  });

  group('insert', () {
    test('stores phone when provided', () async {
      await dataSource.insert(_companion(phone: '555-1234'));
      final rows = await dataSource.getAll();
      expect(rows.first.phone, '555-1234');
    });

    test('stores null phone when not provided', () async {
      await dataSource.insert(_companion());
      final rows = await dataSource.getAll();
      expect(rows.first.phone, isNull);
    });
  });

  group('updateRow', () {
    test('changes name and phone of an existing agent', () async {
      await dataSource.insert(_companion(id: 'ag-1', name: 'Original'));

      await dataSource.updateRow(
        ExchangeAgentsTableCompanion(
          id: const Value('ag-1'),
          name: const Value('Actualizado'),
          phone: const Value('555-9999'),
        ),
      );

      final rows = await dataSource.getAll();
      expect(rows.first.name, 'Actualizado');
      expect(rows.first.phone, '555-9999');
    });
  });

  group('deleteById', () {
    test('removes the agent from the database', () async {
      await dataSource.insert(_companion(id: 'ag-1'));
      await dataSource.deleteById('ag-1');
      final rows = await dataSource.getAll();
      expect(rows, isEmpty);
    });

    test('only removes the targeted agent', () async {
      await dataSource.insert(_companion(id: 'ag-1', name: 'Keep'));
      await dataSource.insert(_companion(id: 'ag-2', name: 'Delete'));
      await dataSource.deleteById('ag-2');
      final rows = await dataSource.getAll();
      expect(rows.length, 1);
      expect(rows.first.id, 'ag-1');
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
