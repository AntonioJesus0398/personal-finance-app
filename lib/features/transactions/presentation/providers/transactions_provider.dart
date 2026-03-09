import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/injection.dart';

/// Watches all transactions reactively.
final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.watchAll();
});

/// Async notifier that handles create / update / delete actions.
class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    final useCase = ref.read(getTransactionsProvider);
    return useCase.execute(const NoParams());
  }

  Future<void> create(Transaction transaction) async {
    final useCase = ref.read(createTransactionProvider);
    await useCase.execute(transaction);
    ref.invalidateSelf();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.update(transaction);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    final useCase = ref.read(deleteTransactionProvider);
    await useCase.execute(id);
    ref.invalidateSelf();
  }
}

final transactionsNotifierProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(
        TransactionsNotifier.new);
