import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/categories/domain/usecases/get_categories.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late GetCategories useCase;
  late MockCategoryRepository mockRepository;

  final testCategories = [
    Category(
      id: 'cat-1',
      name: 'Alimentación',
      type: TransactionType.expense,
      colorValue: 0xFFE53935,
      icon: 'restaurant',
      createdAt: DateTime(2024),
    ),
    Category(
      id: 'cat-2',
      name: 'Salario',
      type: TransactionType.income,
      colorValue: 0xFF00897B,
      icon: 'work',
      createdAt: DateTime(2024),
    ),
  ];

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = GetCategories(mockRepository);
  });

  test('should return list of categories from repository', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => testCategories);

    final result = await useCase.execute(const NoParams());

    expect(result, testCategories);
    verify(() => mockRepository.getAll()).called(1);
  });

  test('should return empty list when no categories exist', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);

    final result = await useCase.execute(const NoParams());

    expect(result, isEmpty);
  });
}
