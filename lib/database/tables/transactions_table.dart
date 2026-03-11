import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Drift table definition for transactions.
class TransactionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get description => text()();
  RealColumn get amount => real()();
  TextColumn get type => text()(); // 'income' | 'expense'
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get paymentMethod =>
      text().withDefault(const Constant('cash'))(); // 'cash' | 'digital'
  TextColumn get categoryId =>
      text().references(CategoriesTable, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get notes => text().nullable()();
  TextColumn get toCurrency => text().nullable()();
  RealColumn get toAmount => real().nullable()();
  TextColumn get employerId => text().nullable()();
  TextColumn get agentId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
