import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/categories/domain/usecases/delete_category.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late DeleteCategory useCase;
  late MockCategoryRepository mockRepository;

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = DeleteCategory(mockRepository);
  });

  test('should call repository delete with the given id', () async {
    when(() => mockRepository.delete(any())).thenAnswer((_) async {});

    await useCase.execute('cat-1');

    verify(() => mockRepository.delete('cat-1')).called(1);
  });
}
