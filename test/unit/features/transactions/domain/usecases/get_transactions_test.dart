import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mis_finanzas/features/transactions/domain/usecases/get_transactions.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late GetTransactions useCase;
  late MockTransactionRepository mockRepository;

  setUp(() {
    mockRepository = MockTransactionRepository();
    useCase = GetTransactions(mockRepository);
  });

  final testTransaction = Transaction(
    id: '1',
    description: 'Groceries',
    amount: 50.0,
    type: TransactionType.expense,
    categoryId: 'cat-food',
    date: DateTime(2024, 1, 15),
    createdAt: DateTime(2024, 1, 15),
    updatedAt: DateTime(2024, 1, 15),
  );

  test('should return list of transactions from repository', () async {
    when(() => mockRepository.getAll())
        .thenAnswer((_) async => [testTransaction]);

    final result = await useCase.execute(const NoParams());

    expect(result, [testTransaction]);
    verify(() => mockRepository.getAll()).called(1);
  });

  test('should return empty list when no transactions exist', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);

    final result = await useCase.execute(const NoParams());

    expect(result, isEmpty);
  });
}
