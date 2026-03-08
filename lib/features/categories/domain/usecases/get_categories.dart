import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';

class GetCategories extends UseCase<List<Category>, NoParams> {
  final CategoryRepository repository;

  GetCategories(this.repository);

  @override
  Future<List<Category>> execute(NoParams params) => repository.getAll();
}
