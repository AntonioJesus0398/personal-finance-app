import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mis_finanzas/features/transactions/domain/usecases/delete_transaction.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late DeleteTransaction useCase;
  late MockTransactionRepository mockRepository;

  setUp(() {
    mockRepository = MockTransactionRepository();
    useCase = DeleteTransaction(mockRepository);
  });

  test('should call repository delete with the given id', () async {
    when(() => mockRepository.delete(any())).thenAnswer((_) async {});

    await useCase.execute('tx-1');

    verify(() => mockRepository.delete('tx-1')).called(1);
  });
}
