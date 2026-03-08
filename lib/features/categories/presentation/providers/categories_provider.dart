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
