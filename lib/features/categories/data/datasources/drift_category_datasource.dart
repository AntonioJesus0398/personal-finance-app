import 'package:mis_finanzas/database/app_database.dart';

import 'category_datasource.dart';

/// Drift/SQLite implementation of [CategoryDataSource].
class DriftCategoryDataSource implements CategoryDataSource {
  final AppDatabase _db;

  DriftCategoryDataSource(this._db);

  @override
  Future<List<CategoriesTableData>> getAll() =>
      _db.select(_db.categoriesTable).get();

  @override
  Future<CategoriesTableData?> getById(String id) =>
      (_db.select(_db.categoriesTable)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  @override
  Future<List<CategoriesTableData>> getByType(String type) =>
      (_db.select(_db.categoriesTable)..where((c) => c.type.equals(type)))
          .get();

  @override
  Future<void> insert(CategoriesTableCompanion companion) =>
      _db.into(_db.categoriesTable).insert(companion);

  @override
  Future<void> updateRow(CategoriesTableCompanion companion) =>
      (_db.update(_db.categoriesTable)
            ..where((c) => c.id.equals(companion.id.value)))
          .write(companion);

  @override
  Future<void> deleteById(String id) =>
      (_db.delete(_db.categoriesTable)..where((c) => c.id.equals(id))).go();

  @override
  Stream<List<CategoriesTableData>> watchAll() =>
      _db.select(_db.categoriesTable).watch();
}
