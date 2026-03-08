import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

/// Contract for category data access.
abstract class CategoryRepository {
  /// Returns all categories.
  Future<List<Category>> getAll();

  /// Returns categories filtered by [type].
  Future<List<Category>> getByType(TransactionType type);

  /// Returns a single category by [id]. Throws [NotFoundException] if not found.
  Future<Category> getById(String id);

  /// Persists a new [category].
  Future<void> create(Category category);

  /// Updates an existing [category].
  Future<void> update(Category category);

  /// Deletes the category with the given [id].
  Future<void> delete(String id);

  /// Watches all categories, emitting a new list on every change.
  Stream<List<Category>> watchAll();
}
