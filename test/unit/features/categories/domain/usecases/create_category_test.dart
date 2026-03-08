import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/categories/domain/usecases/create_category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late CreateCategory useCase;
  late MockCategoryRepository mockRepository;

  final testCategory = Category(
    id: '1',
    name: 'Alimentación',
    type: TransactionType.expense,
    colorValue: 0xFFE53935,
    icon: 'restaurant',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = CreateCategory(mockRepository);
    registerFallbackValue(testCategory);
  });

  test('should call repository create with the given category', () async {
    when(() => mockRepository.create(any())).thenAnswer((_) async {});

    await useCase.execute(testCategory);

    verify(() => mockRepository.create(testCategory)).called(1);
  });
}
