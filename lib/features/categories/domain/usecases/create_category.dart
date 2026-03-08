import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';

class CreateCategory extends UseCase<void, Category> {
  final CategoryRepository repository;

  CreateCategory(this.repository);

  @override
  Future<void> execute(Category params) => repository.create(params);
}
