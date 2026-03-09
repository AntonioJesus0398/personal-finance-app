import 'package:mis_finanzas/database/app_database.dart';

abstract class EmployerDataSource {
  Stream<List<EmployersTableData>> watchAll();
  Future<List<EmployersTableData>> getAll();
  Future<void> insert(EmployersTableCompanion data);
  Future<void> updateRow(EmployersTableCompanion data);
  Future<void> deleteById(String id);
}
