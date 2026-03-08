import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';

class CreateTransaction extends UseCase<void, Transaction> {
  final TransactionRepository repository;

  CreateTransaction(this.repository);

  @override
  Future<void> execute(Transaction params) => repository.create(params);
}
