import 'package:drift/drift.dart';

/// Drift table definition for exchange agents.
class ExchangeAgentsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
