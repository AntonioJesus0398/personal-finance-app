import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';

class DeleteCategory extends UseCase<void, String> {
  final CategoryRepository repository;

  DeleteCategory(this.repository);

  @override
  Future<void> execute(String id) => repository.delete(id);
}
