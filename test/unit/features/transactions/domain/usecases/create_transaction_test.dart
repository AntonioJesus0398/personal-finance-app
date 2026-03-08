import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mis_finanzas/features/transactions/domain/usecases/create_transaction.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late CreateTransaction useCase;
  late MockTransactionRepository mockRepository;

  final testTransaction = Transaction(
    id: '1',
    description: 'Salary',
    amount: 3000.0,
    type: TransactionType.income,
    categoryId: 'cat-salary',
    date: DateTime(2024, 1, 1),
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
  );

  setUp(() {
    mockRepository = MockTransactionRepository();
    useCase = CreateTransaction(mockRepository);
    registerFallbackValue(testTransaction);
  });

  test('should call repository create with the given transaction', () async {
    when(() => mockRepository.create(any())).thenAnswer((_) async {});

    await useCase.execute(testTransaction);

    verify(() => mockRepository.create(testTransaction)).called(1);
  });
}
