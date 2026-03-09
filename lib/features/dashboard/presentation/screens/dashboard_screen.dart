import 'dart:math' show max;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/presentation/providers/categories_provider.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/presentation/providers/transactions_provider.dart';

const _monthNames = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

// ── Screen ──────────────────────────────────────────────────────────────────

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String? _selectedCurrency;

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsStreamProvider);
    final categories = ref.watch(categoriesStreamProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen')),
      body: txAsync.when(
        data: (transactions) {
          final currencies = transactions
              .where((t) => !t.isExchange)
              .map((t) => t.currency)
              .toSet()
              .toList()
            ..sort();

          final currency = currencies.contains(_selectedCurrency)
              ? _selectedCurrency!
              : currencies.isNotEmpty
                  ? currencies.first
                  : 'USD';

          return _DashboardBody(
            transactions: transactions,
            categories: categories,
            currencies: currencies,
            currency: currency,
            onCurrencyChanged: (c) => setState(() => _selectedCurrency = c),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

// ── Body ────────────────────────────────────────────────────────────────────

class _DashboardBody extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final List<String> currencies;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;

  const _DashboardBody({
    required this.transactions,
    required this.categories,
    required this.currencies,
    required this.currency,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = symbolFor(currency);
    final now = DateTime.now();

    final nonExchange = transactions
        .where((t) => !t.isExchange && t.currency == currency)
        .toList();

    final incomeTotal =
        nonExchange.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final expenseTotal = nonExchange
        .where((t) => t.isExpense)
        .fold(0.0, (s, t) => s + t.amount);
    final balance = incomeTotal - expenseTotal;

    final thisMonth = nonExchange
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
    final thisMonthBalance =
        thisMonth.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount) -
            thisMonth
                .where((t) => t.isExpense)
                .fold(0.0, (s, t) => s + t.amount);

    final savingsRate =
        incomeTotal > 0 ? (balance / incomeTotal * 100) : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Currency selector
          if (currencies.length > 1) ...[
            _CurrencySelector(
              currencies: currencies,
              selected: currency,
              onChanged: onCurrencyChanged,
            ),
            const SizedBox(height: 16),
          ],

          // Stat cards
          Row(children: [
            Expanded(
              child: _StatCard(
                label: 'Balance total',
                value: '$symbol${_fmt(balance)}',
                icon: Icons.account_balance_wallet_outlined,
                color: balance >= 0 ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Ingresos',
                value: '$symbol${_fmt(incomeTotal)}',
                icon: Icons.arrow_circle_down_outlined,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Gastos',
                value: '$symbol${_fmt(expenseTotal)}',
                icon: Icons.arrow_circle_up_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'Este mes',
                value: '$symbol${_fmt(thisMonthBalance)}',
                icon: Icons.calendar_today_outlined,
                color:
                    thisMonthBalance >= 0 ? Colors.green : Colors.red,
              ),
            ),
            if (savingsRate != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Tasa de ahorro',
                  value: '${savingsRate.toStringAsFixed(1)}%',
                  icon: Icons.savings_outlined,
                  color: savingsRate >= 0 ? Colors.blue : Colors.red,
                ),
              ),
            ],
          ]),

          const SizedBox(height: 16),

          // Charts row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _MonthlyChart(
                  transactions: nonExchange,
                  symbol: symbol,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _CategoryChart(
                  transactions:
                      nonExchange.where((t) => t.isExpense).toList(),
                  categories: categories,
                  symbol: symbol,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Recent transactions
          Text(
            'Últimas transacciones',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No hay transacciones aún')),
            )
          else
            ...transactions.take(8).map((t) => _RecentTile(transaction: t)),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(2);
  }
}

// ── Currency selector ────────────────────────────────────────────────────────

class _CurrencySelector extends StatelessWidget {
  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onChanged;

  const _CurrencySelector({
    required this.currencies,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.language, size: 16),
        const SizedBox(width: 8),
        SegmentedButton<String>(
          segments: currencies
              .map((c) => ButtonSegment(value: c, label: Text(c)))
              .toList(),
          selected: {selected},
          onSelectionChanged: (v) => onChanged(v.first),
          style: const ButtonStyle(
              visualDensity: VisualDensity.compact),
        ),
      ],
    );
  }
}

// ── Stat card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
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
            Row(children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Monthly bar chart ────────────────────────────────────────────────────────

class _MonthlyChart extends StatelessWidget {
  final List<Transaction> transactions;
  final String symbol;

  const _MonthlyChart({required this.transactions, required this.symbol});

  List<({String label, double income, double expense})> get _monthlyData {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final d = DateTime(now.year, now.month - 5 + i);
      final month = transactions.where(
          (t) => t.date.year == d.year && t.date.month == d.month);
      return (
        label: _monthNames[d.month - 1],
        income:
            month.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount),
        expense:
            month.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount),
      );
    });
  }

  static String _yLabel(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final data = _monthlyData;
    final scheme = Theme.of(context).colorScheme;
    final maxY = data.fold(
            0.0, (m, d) => max(m, max(d.income, d.expense))) *
        1.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Ingresos vs Gastos — últimos 6 meses',
                  style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              _Dot(color: Colors.green, label: 'Ingresos'),
              const SizedBox(width: 12),
              _Dot(color: scheme.error, label: 'Gastos'),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: maxY == 0
                  ? const Center(child: Text('Sin datos en los últimos 6 meses'))
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxY,
                        barGroups: List.generate(
                          6,
                          (i) => BarChartGroupData(
                            x: i,
                            barsSpace: 4,
                            barRods: [
                              BarChartRodData(
                                toY: data[i].income,
                                color: Colors.green,
                                width: 14,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4)),
                              ),
                              BarChartRodData(
                                toY: data[i].expense,
                                color: scheme.error,
                                width: 14,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4)),
                              ),
                            ],
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (v, _) => Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(data[v.toInt()].label,
                                    style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 58,
                              getTitlesWidget: (v, _) => Text(
                                '$symbol${_yLabel(v)}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Category donut chart ─────────────────────────────────────────────────────

class _CategoryChart extends StatelessWidget {
  final List<Transaction> transactions; // expenses only
  final List<Category> categories;
  final String symbol;

  const _CategoryChart({
    required this.transactions,
    required this.categories,
    required this.symbol,
  });

  List<({String label, double value, Color color})> get _sections {
    final totals = <String, double>{};
    for (final t in transactions) {
      final key = t.categoryId ?? '';
      totals[key] = (totals[key] ?? 0) + t.amount;
    }
    if (totals.isEmpty) return [];

    final catMap = {for (final c in categories) c.id: c};
    final result = totals.entries.map((e) {
      final cat = catMap[e.key];
      return (
        label: cat?.name ?? 'Sin categoría',
        value: e.value,
        color: Color(cat?.colorValue ?? 0xFF9E9E9E),
      );
    }).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final total = sections.fold(0.0, (s, x) => s + x.value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gastos por categoría',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            if (sections.isEmpty)
              const SizedBox(
                height: 220,
                child: Center(child: Text('Sin gastos registrados')),
              )
            else ...[
              SizedBox(
                height: 190,
                child: PieChart(
                  PieChartData(
                    sections: sections.map((s) {
                      final pct = s.value / total * 100;
                      return PieChartSectionData(
                        value: s.value,
                        color: s.color,
                        title:
                            pct >= 7 ? '${pct.toStringAsFixed(0)}%' : '',
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        radius: 80,
                      );
                    }).toList(),
                    centerSpaceRadius: 0,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: sections.map((s) {
                  final pct = s.value / total * 100;
                  return _LegendItem(
                    color: s.color,
                    label: s.label,
                    detail:
                        '$symbol${s.value.toStringAsFixed(0)} (${pct.toStringAsFixed(0)}%)',
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Recent transaction tile ──────────────────────────────────────────────────

class _RecentTile extends StatelessWidget {
  final Transaction transaction;

  const _RecentTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = transaction;

    if (t.isExchange) {
      return ListTile(
        dense: true,
        leading: Icon(Icons.currency_exchange, color: scheme.primary, size: 20),
        title: Text(t.description,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis),
        subtitle: Text('${t.date.day}/${t.date.month}/${t.date.year}',
            style: const TextStyle(fontSize: 11)),
        trailing: Text(
          '${t.amount.toStringAsFixed(2)} ${t.currency}'
          ' → '
          '${t.toAmount?.toStringAsFixed(2) ?? '?'} ${t.toCurrency ?? ''}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      );
    }

    final color = t.isIncome ? Colors.green : scheme.error;
    return ListTile(
      dense: true,
      leading: Icon(
        t.isIncome ? Icons.arrow_circle_down : Icons.arrow_circle_up,
        color: color,
        size: 20,
      ),
      title: Text(t.description,
          style: const TextStyle(fontSize: 13),
          overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${t.date.day}/${t.date.month}/${t.date.year} · ${t.currency}',
        style: const TextStyle(fontSize: 11),
      ),
      trailing: Text(
        '${t.isExpense ? '-' : '+'}${t.currencySymbol}${t.amount.toStringAsFixed(2)}',
        style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}

// ── Legend helpers ───────────────────────────────────────────────────────────

class _Dot extends StatelessWidget {
  final Color color;
  final String label;

  const _Dot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12)),
    ]);
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String detail;

  const _LegendItem(
      {required this.color, required this.label, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text('$label: $detail',
          style: const TextStyle(fontSize: 11),
          overflow: TextOverflow.ellipsis),
    ]);
  }
}
