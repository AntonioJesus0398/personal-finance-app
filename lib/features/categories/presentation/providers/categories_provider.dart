import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/injection.dart';

/// Watches all categories reactively.
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.watchAll();
});

/// Simple future provider for one-time reads.
final categoriesFutureProvider = FutureProvider<List<Category>>((ref) {
  final useCase = ref.read(getCategoriesProvider);
  return useCase.execute(const NoParams());
});

/// Async notifier that handles create / update / delete actions.
class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    final useCase = ref.read(getCategoriesProvider);
    return useCase.execute(const NoParams());
  }

  Future<void> create(Category category) async {
    await ref.read(createCategoryProvider).execute(category);
    ref.invalidateSelf();
  }

  Future<void> edit(Category category) async {
    await ref.read(updateCategoryProvider).execute(category);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(deleteCategoryProvider).execute(id);
    ref.invalidateSelf();
  }
}

final categoriesNotifierProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
        CategoriesNotifier.new);
