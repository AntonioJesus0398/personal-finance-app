import 'package:mis_finanzas/core/error/exceptions.dart';
import 'package:mis_finanzas/features/categories/data/datasources/category_datasource.dart';
import 'package:mis_finanzas/features/categories/data/models/category_model.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryDataSource _dataSource;

  CategoryRepositoryImpl(this._dataSource);

  @override
  Future<List<Category>> getAll() async {
    final rows = await _dataSource.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<Category>> getByType(TransactionType type) async {
    final rows = await _dataSource
        .getByType(type == TransactionType.income ? 'income' : 'expense');
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<Category> getById(String id) async {
    final row = await _dataSource.getById(id);
    if (row == null) throw NotFoundException('Category $id not found');
    return row.toEntity();
  }

  @override
  Future<void> create(Category category) =>
      _dataSource.insert(category.toCompanion());

  @override
  Future<void> update(Category category) =>
      _dataSource.updateRow(category.toCompanion());

  @override
  Future<void> delete(String id) => _dataSource.deleteById(id);

  @override
  Stream<List<Category>> watchAll() =>
      _dataSource.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());
}
