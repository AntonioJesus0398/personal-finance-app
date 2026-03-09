import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/employers/data/datasources/employer_datasource.dart';

class DriftEmployerDataSource implements EmployerDataSource {
  DriftEmployerDataSource(this._db);
  final AppDatabase _db;

  @override
  Stream<List<EmployersTableData>> watchAll() =>
      _db.select(_db.employersTable).watch();

  @override
  Future<List<EmployersTableData>> getAll() =>
      _db.select(_db.employersTable).get();

  @override
  Future<void> insert(EmployersTableCompanion data) =>
      _db.into(_db.employersTable).insert(data);

  @override
  Future<void> updateRow(EmployersTableCompanion data) =>
      (_db.update(_db.employersTable)
            ..where((t) => t.id.equals(data.id.value)))
          .write(data);

  @override
  Future<void> deleteById(String id) =>
      (_db.delete(_db.employersTable)..where((t) => t.id.equals(id))).go();
}
