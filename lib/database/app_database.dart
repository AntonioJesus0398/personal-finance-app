import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/categories_table.dart';
import 'tables/employers_table.dart';
import 'tables/exchange_agents_table.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [CategoriesTable, EmployersTable, ExchangeAgentsTable, TransactionsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // Used for testing — accepts an in-memory database executor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: add currency column to transactions (default 'USD')
            await m.addColumn(
              transactionsTable,
              transactionsTable.currency,
            );
          }
          if (from < 3) {
            // v3: add paymentMethod column to transactions (default 'cash')
            await m.addColumn(
              transactionsTable,
              transactionsTable.paymentMethod,
            );
          }
          if (from < 4) {
            // v4: add toCurrency and toAmount for exchange transactions
            await m.addColumn(
              transactionsTable,
              transactionsTable.toCurrency,
            );
            await m.addColumn(
              transactionsTable,
              transactionsTable.toAmount,
            );
          }
          if (from < 5) {
            // v5: add employers table + employerId on transactions
            await m.createTable(employersTable);
            await m.addColumn(
              transactionsTable,
              transactionsTable.employerId,
            );
          }
          if (from < 6) {
            // v6: add exchange_agents table + agentId on transactions
            await m.createTable(exchangeAgentsTable);
            await m.addColumn(
              transactionsTable,
              transactionsTable.agentId,
            );
          }
        },
      );

  Future<void> _seedDefaultCategories() async {
    final now = DateTime.now();
    final defaults = [
      CategoriesTableCompanion.insert(
        id: 'cat-food',
        name: 'Alimentación',
        type: 'expense',
        colorValue: 0xFFE53935,
        icon: 'restaurant',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-transport',
        name: 'Transporte',
        type: 'expense',
        colorValue: 0xFF1E88E5,
        icon: 'directions_car',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-health',
        name: 'Salud',
        type: 'expense',
        colorValue: 0xFF43A047,
        icon: 'local_hospital',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-entertainment',
        name: 'Entretenimiento',
        type: 'expense',
        colorValue: 0xFF8E24AA,
        icon: 'movie',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-salary',
        name: 'Salario',
        type: 'income',
        colorValue: 0xFF00897B,
        icon: 'work',
        createdAt: now,
      ),
      CategoriesTableCompanion.insert(
        id: 'cat-other-income',
        name: 'Otros ingresos',
        type: 'income',
        colorValue: 0xFF6D4C41,
        icon: 'attach_money',
        createdAt: now,
      ),
    ];

    for (final cat in defaults) {
      await into(categoriesTable).insert(cat);
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'mis_finanzas.db'));
    return NativeDatabase.createInBackground(file);
  });
}
