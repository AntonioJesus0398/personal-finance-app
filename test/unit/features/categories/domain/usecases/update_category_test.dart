import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/categories/domain/usecases/update_category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late UpdateCategory useCase;
  late MockCategoryRepository mockRepository;

  final testCategory = Category(
    id: '1',
    name: 'Transporte',
    type: TransactionType.expense,
    colorValue: 0xFF1E88E5,
    icon: 'directions_car',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = UpdateCategory(mockRepository);
    registerFallbackValue(testCategory);
  });

  test('should call repository update with the given category', () async {
    when(() => mockRepository.update(any())).thenAnswer((_) async {});

    await useCase.execute(testCategory);

    verify(() => mockRepository.update(testCategory)).called(1);
  });
}
