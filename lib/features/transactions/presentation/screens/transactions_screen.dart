import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/employers/presentation/providers/employers_provider.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:mis_finanzas/features/transactions/presentation/widgets/transaction_form_dialog.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transacciones')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const TransactionFormDialog(),
        ),
        tooltip: 'Nueva transacción',
        child: const Icon(Icons.add),
      ),
      body: transactionsAsync.when(
        data: (transactions) => transactions.isEmpty
            ? const Center(child: Text('No hay transacciones registradas'))
            : ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) =>
                    _TransactionTile(transaction: transactions[index]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  final Transaction transaction;

  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (transaction.isExchange) {
      return _buildExchangeTile(context, ref);
    }

    final color = transaction.isIncome
        ? Colors.green
        : Theme.of(context).colorScheme.error;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.1),
        child: Icon(
          transaction.isIncome ? Icons.add : Icons.remove,
          color: color,
        ),
      ),
      title: Text(transaction.description),
      subtitle: _buildSubtitle(context, ref),
      trailing: Text(
        '${transaction.isExpense ? '-' : '+'}${transaction.currencySymbol}${transaction.amount.toStringAsFixed(2)}',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      onLongPress: () => _confirmDelete(context, ref),
    );
  }

  Widget _buildExchangeTile(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.secondaryContainer,
        child: Icon(Icons.currency_exchange, color: scheme.onSecondaryContainer),
      ),
      title: Text(transaction.description),
      subtitle: Row(
        children: [
          Icon(
            transaction.paymentMethod == PaymentMethod.digital
                ? Icons.credit_card
                : Icons.payments,
            size: 13,
            color: scheme.outline,
          ),
          const SizedBox(width: 4),
          Text(
            '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
          ),
        ],
      ),
      trailing: Text(
        '${transaction.amount.toStringAsFixed(2)} ${transaction.currency}'
        ' → '
        '${transaction.toAmount?.toStringAsFixed(2) ?? '?'} ${transaction.toCurrency ?? ''}',
        style: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
      onLongPress: () => _confirmDelete(context, ref),
    );
  }

  Widget _buildSubtitle(BuildContext context, WidgetRef ref) {
    final employers = ref.watch(employersStreamProvider).valueOrNull ?? [];
    final employer = transaction.employerId != null
        ? employers.where((e) => e.id == transaction.employerId).firstOrNull
        : null;

    return Row(
      children: [
        Icon(
          transaction.paymentMethod == PaymentMethod.digital
              ? Icons.credit_card
              : Icons.payments,
          size: 13,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(width: 4),
        Text(
          '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'
          ' · ${transaction.currency}'
          '${employer != null ? ' · ${employer.name}' : ''}',
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar transacción'),
        content: Text('¿Eliminar "${transaction.description}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(transactionsNotifierProvider.notifier).remove(transaction.id);
    }
  }
}
