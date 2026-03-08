import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';

class DeleteTransaction extends UseCase<void, String> {
  final TransactionRepository repository;

  DeleteTransaction(this.repository);

  @override
  Future<void> execute(String id) => repository.delete(id);
}
