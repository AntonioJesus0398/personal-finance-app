import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/presentation/providers/transactions_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen')),
      body: transactionsAsync.when(
        data: (transactions) => _DashboardContent(transactions: transactions),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final List<Transaction> transactions;

  const _DashboardContent({required this.transactions});

  /// Distinct currencies used in income/expense transactions (exchanges excluded).
  Set<String> get _currencies => transactions
      .where((t) => !t.isExchange)
      .map((t) => t.currency)
      .toSet();

  bool get _isMultiCurrency => _currencies.length > 1;

  List<Transaction> get _exchanges =>
      transactions.where((t) => t.isExchange).toList();

  /// Totals grouped by currency code (exchanges excluded).
  Map<String, double> _totals(bool income) {
    final result = <String, double>{};
    for (final t in transactions
        .where((t) => t.isIncome == income && !t.isExchange)) {
      result[t.currency] = (result[t.currency] ?? 0) + t.amount;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final incomeTotals = _totals(true);
    final expenseTotals = _totals(false);
    final exchanges = _exchanges;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isMultiCurrency)
            Card(
              color: colorScheme.secondaryContainer,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16,
                        color: colorScheme.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tienes transacciones en múltiples monedas '
                        '(${_currencies.join(', ')}). '
                        'Los totales se muestran por moneda.',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Summary cards — one per currency
          ..._currencies.map((currency) {
            final income = incomeTotals[currency] ?? 0;
            final expense = expenseTotals[currency] ?? 0;
            final balance = income - expense;
            final symbol = symbolFor(currency);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isMultiCurrency)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6, top: 4),
                    child: Text(
                      currency,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: colorScheme.primary),
                    ),
                  ),
                _SummaryCard(
                  label: 'Balance total',
                  amount: balance,
                  symbol: symbol,
                  color: balance >= 0 ? Colors.green : Colors.red,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: 'Ingresos',
                        amount: income,
                        symbol: symbol,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryCard(
                        label: 'Gastos',
                        amount: expense,
                        symbol: symbol,
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            );
          }),

          // Recent exchanges section
          if (exchanges.isNotEmpty) ...[
            Text(
              'Cambios recientes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...exchanges.take(5).map(
                  (t) => Card(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: ListTile(
                      leading: Icon(
                        Icons.currency_exchange,
                        color: colorScheme.primary,
                      ),
                      title: Text(t.description),
                      subtitle: Text(
                        '${t.date.day}/${t.date.month}/${t.date.year}',
                      ),
                      trailing: Text(
                        '${t.amount.toStringAsFixed(2)} ${t.currency}'
                        ' → '
                        '${t.toAmount?.toStringAsFixed(2) ?? '?'} ${t.toCurrency ?? ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
          ],

          Text(
            'Últimas transacciones',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (transactions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No hay transacciones aún'),
              ),
            )
          else
            ...transactions.take(5).map(
                  (t) => t.isExchange
                      ? ListTile(
                          leading: Icon(Icons.currency_exchange,
                              color: colorScheme.primary),
                          title: Text(t.description),
                          subtitle: Text(
                            '${t.date.day}/${t.date.month}/${t.date.year}',
                          ),
                          trailing: Text(
                            '${t.amount.toStringAsFixed(2)} ${t.currency}'
                            ' → '
                            '${t.toAmount?.toStringAsFixed(2) ?? '?'} ${t.toCurrency ?? ''}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        )
                      : ListTile(
                          leading: Icon(
                            t.isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: t.isIncome ? Colors.green : colorScheme.error,
                          ),
                          title: Text(t.description),
                          subtitle: Text(t.currency),
                          trailing: Text(
                            '${t.isExpense ? '-' : '+'}${t.currencySymbol}${t.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: t.isIncome
                                  ? Colors.green
                                  : colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String symbol;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.symbol,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              '$symbol${amount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
