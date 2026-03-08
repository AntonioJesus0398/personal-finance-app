import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransactions extends UseCase<List<Transaction>, NoParams> {
  final TransactionRepository repository;

  GetTransactions(this.repository);

  @override
  Future<List<Transaction>> execute(NoParams params) =>
      repository.getAll();
}
