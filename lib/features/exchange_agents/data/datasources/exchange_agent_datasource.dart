import 'package:mis_finanzas/database/app_database.dart';

abstract class ExchangeAgentDataSource {
  Stream<List<ExchangeAgentsTableData>> watchAll();
  Future<List<ExchangeAgentsTableData>> getAll();
  Future<void> insert(ExchangeAgentsTableCompanion data);
  Future<void> updateRow(ExchangeAgentsTableCompanion data);
  Future<void> deleteById(String id);
}
