import 'package:mis_finanzas/database/app_database.dart';

/// Contract for the category data source.
abstract class CategoryDataSource {
  Future<List<CategoriesTableData>> getAll();
  Future<CategoriesTableData?> getById(String id);
  Future<List<CategoriesTableData>> getByType(String type);
  Future<void> insert(CategoriesTableCompanion companion);
  Future<void> updateRow(CategoriesTableCompanion companion);
  Future<void> deleteById(String id);
  Stream<List<CategoriesTableData>> watchAll();
}
