import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';
import 'package:mis_finanzas/core/services/excel_export_service.dart';
import 'package:mis_finanzas/features/categories/presentation/providers/categories_provider.dart';
import 'package:mis_finanzas/features/employers/presentation/providers/employers_provider.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/providers/exchange_agents_provider.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:mis_finanzas/features/transactions/presentation/widgets/transaction_form_dialog.dart';

const _salaryCategoryId = 'cat-salary';

enum _SortField { date, amount }

// ── Screen ─────────────────────────────────────────────────────────────────

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Filters
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String? _filterCategoryId;
  String? _filterCurrency;
  double? _minAmount;
  double? _maxAmount;
  String? _filterEmployerId;
  String? _filterAgentId;
  bool _showFilters = false;

  // Sort
  _SortField _sortBy = _SortField.date;
  bool _sortAsc = false;

  bool _isExporting = false;

  static const _tabs = [
    (label: 'Todas', icon: Icons.list),
    (label: 'Gastos', icon: Icons.remove_circle_outline),
    (label: 'Ingresos', icon: Icons.add_circle_outline),
    (label: 'Pagos', icon: Icons.work_outline),
    (label: 'Cambios', icon: Icons.currency_exchange),
  ];

  int get _activeFilterCount {
    int n = 0;
    if (_dateFrom != null || _dateTo != null) n++;
    if (_filterCategoryId != null) n++;
    if (_filterCurrency != null) n++;
    if (_minAmount != null || _maxAmount != null) n++;
    if (_filterEmployerId != null) n++;
    if (_filterAgentId != null) n++;
    return n;
  }

  void _clearFilters() => setState(() {
        _dateFrom = null;
        _dateTo = null;
        _filterCategoryId = null;
        _filterCurrency = null;
        _minAmount = null;
        _maxAmount = null;
        _filterEmployerId = null;
        _filterAgentId = null;
      });

  Future<void> _exportToExcel(List<Transaction> transactions) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final defaultName = 'transacciones_$timestamp';
    final docsDir = await getApplicationDocumentsDirectory();
    if (!mounted) return;

    final savePath = await showDialog<String>(
      context: context,
      builder: (_) => _SaveExcelDialog(
        defaultFileName: defaultName,
        defaultDir: docsDir.path,
      ),
    );

    if (savePath == null) return;

    setState(() => _isExporting = true);
    try {
      final categories = ref.read(categoriesStreamProvider).valueOrNull ?? [];
      final employers = ref.read(employersStreamProvider).valueOrNull ?? [];

      final filtered = _applyFiltersAndSort(
        _filterByTab(transactions, _tabController.index),
      );

      await ExcelExportService.export(
        transactions: filtered,
        categories: categories,
        employers: employers,
        savePath: savePath,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exportado: $savePath'),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Transaction> _filterByTab(List<Transaction> all, int i) => switch (i) {
        1 => all.where((t) => t.type == TransactionType.expense).toList(),
        2 => all.where((t) => t.type == TransactionType.income).toList(),
        3 => all
            .where((t) =>
                t.type == TransactionType.income &&
                t.categoryId == _salaryCategoryId)
            .toList(),
        4 => all.where((t) => t.type == TransactionType.exchange).toList(),
        _ => all,
      };

  List<Transaction> _applyFiltersAndSort(List<Transaction> list) {
    final result = list.where((t) {
      if (_dateFrom != null && t.date.isBefore(_dateFrom!)) return false;
      if (_dateTo != null &&
          t.date.isAfter(_dateTo!.add(const Duration(days: 1)))) {
        return false;
      }
      if (_filterCategoryId != null && t.categoryId != _filterCategoryId) {
        return false;
      }
      if (_filterCurrency != null && t.currency != _filterCurrency) {
        return false;
      }
      if (_minAmount != null && t.amount < _minAmount!) return false;
      if (_maxAmount != null && t.amount > _maxAmount!) return false;
      if (_filterEmployerId != null && t.employerId != _filterEmployerId) {
        return false;
      }
      if (_filterAgentId != null && t.agentId != _filterAgentId) return false;
      return true;
    }).toList();

    result.sort((a, b) {
      final cmp = _sortBy == _SortField.date
          ? a.date.compareTo(b.date)
          : a.amount.compareTo(b.amount);
      return _sortAsc ? cmp : -cmp;
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final tabIndex = _tabController.index;
    // Category filter not relevant for "Pagos" (always salary) or "Cambios"
    final showCategory = tabIndex != 3 && tabIndex != 4;
    // Employer filter not relevant for "Cambios"
    final showEmployer = tabIndex != 4;
    // Agent filter only for "Todas" and "Cambios"
    final showAgent = tabIndex == 0 || tabIndex == 4;
    // Limit category list to the type shown in each tab (null = show all)
    final categoryTypeFilter = switch (tabIndex) {
      1 => TransactionType.expense,
      2 => TransactionType.income,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones'),
        actions: [
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Exportar a Excel',
              onPressed: () => _exportToExcel(transactionsAsync.valueOrNull ?? []),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs:
              _tabs.map((t) => Tab(icon: Icon(t.icon), text: t.label)).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const TransactionFormDialog(),
        ),
        tooltip: 'Nueva transacción',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Material(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  _SortButton(
                    tooltip: 'Ordenar por fecha',
                    icon: Icons.calendar_today,
                    label: 'Fecha',
                    active: _sortBy == _SortField.date,
                    ascending: _sortAsc,
                    onTap: () => setState(() {
                      if (_sortBy == _SortField.date) {
                        _sortAsc = !_sortAsc;
                      } else {
                        _sortBy = _SortField.date;
                        _sortAsc = false;
                      }
                    }),
                  ),
                  const SizedBox(width: 4),
                  _SortButton(
                    tooltip: 'Ordenar por monto',
                    icon: Icons.attach_money,
                    label: 'Monto',
                    active: _sortBy == _SortField.amount,
                    ascending: _sortAsc,
                    onTap: () => setState(() {
                      if (_sortBy == _SortField.amount) {
                        _sortAsc = !_sortAsc;
                      } else {
                        _sortBy = _SortField.amount;
                        _sortAsc = false;
                      }
                    }),
                  ),
                  const Spacer(),
                  Badge(
                    isLabelVisible: _activeFilterCount > 0,
                    label: Text('$_activeFilterCount'),
                    child: TextButton.icon(
                      icon: Icon(_showFilters
                          ? Icons.filter_list_off
                          : Icons.filter_list),
                      label:
                          Text(_showFilters ? 'Ocultar filtros' : 'Filtros'),
                      onPressed: () =>
                          setState(() => _showFilters = !_showFilters),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _showFilters
                ? _FiltersPanel(
                    dateFrom: _dateFrom,
                    dateTo: _dateTo,
                    categoryId: _filterCategoryId,
                    currency: _filterCurrency,
                    minAmount: _minAmount,
                    maxAmount: _maxAmount,
                    employerId: _filterEmployerId,
                    agentId: _filterAgentId,
                    showCategory: showCategory,
                    categoryTypeFilter: categoryTypeFilter,
                    showEmployer: showEmployer,
                    showAgent: showAgent,
                    hasActiveFilters: _activeFilterCount > 0,
                    onDateChanged: (from, to) =>
                        setState(() { _dateFrom = from; _dateTo = to; }),
                    onCategoryChanged: (v) =>
                        setState(() => _filterCategoryId = v),
                    onCurrencyChanged: (v) =>
                        setState(() => _filterCurrency = v),
                    onAmountChanged: (min, max) =>
                        setState(() { _minAmount = min; _maxAmount = max; }),
                    onEmployerChanged: (v) =>
                        setState(() => _filterEmployerId = v),
                    onAgentChanged: (v) =>
                        setState(() => _filterAgentId = v),
                    onClear: _clearFilters,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => TabBarView(
                controller: _tabController,
                children: List.generate(_tabs.length, (i) {
                  final filtered = _applyFiltersAndSort(
                    _filterByTab(transactions, i),
                  );
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text('No hay ${_tabs[i].label.toLowerCase()}'),
                    );
                  }
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _TransactionTile(transaction: filtered[index]),
                  );
                }),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sort button ─────────────────────────────────────────────────────────────

class _SortButton extends StatelessWidget {
  final String tooltip;
  final String label;
  final IconData icon;
  final bool active;
  final bool ascending;
  final VoidCallback onTap;

  const _SortButton({
    required this.tooltip,
    required this.label,
    required this.icon,
    required this.active,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      color: color,
                      fontWeight:
                          active ? FontWeight.bold : FontWeight.normal)),
              const SizedBox(width: 2),
              Icon(
                active
                    ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
                    : Icons.unfold_more,
                size: 14,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Filters panel ───────────────────────────────────────────────────────────

class _FiltersPanel extends ConsumerWidget {
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? categoryId;
  final String? currency;
  final double? minAmount;
  final double? maxAmount;
  final String? employerId;
  final String? agentId;
  final bool showCategory;
  final TransactionType? categoryTypeFilter;
  final bool showEmployer;
  final bool showAgent;
  final bool hasActiveFilters;
  final void Function(DateTime?, DateTime?) onDateChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onCurrencyChanged;
  final void Function(double?, double?) onAmountChanged;
  final ValueChanged<String?> onEmployerChanged;
  final ValueChanged<String?> onAgentChanged;
  final VoidCallback onClear;

  const _FiltersPanel({
    required this.dateFrom,
    required this.dateTo,
    required this.categoryId,
    required this.currency,
    required this.minAmount,
    required this.maxAmount,
    required this.employerId,
    required this.agentId,
    required this.showCategory,
    required this.categoryTypeFilter,
    required this.showEmployer,
    required this.showAgent,
    required this.hasActiveFilters,
    required this.onDateChanged,
    required this.onCategoryChanged,
    required this.onCurrencyChanged,
    required this.onAmountChanged,
    required this.onEmployerChanged,
    required this.onAgentChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allCategories = ref.watch(categoriesStreamProvider).valueOrNull ?? [];
    final categories = categoryTypeFilter == null
        ? allCategories
        : allCategories.where((c) => c.type == categoryTypeFilter).toList();
    final employers = ref.watch(employersStreamProvider).valueOrNull ?? [];
    final agents = ref.watch(exchangeAgentsStreamProvider).valueOrNull ?? [];

    return Material(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _DateChip(
              dateFrom: dateFrom,
              dateTo: dateTo,
              onChanged: onDateChanged,
            ),
            if (showCategory)
              _DropdownFilter<String>(
                label: 'Categoría',
                value: categories.any((c) => c.id == categoryId)
                    ? categoryId
                    : null,
                items: categories
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: onCategoryChanged,
              ),
            _DropdownFilter<String>(
              label: 'Moneda',
              value: currency,
              items: kSupportedCurrencies
                  .map((c) => DropdownMenuItem(
                      value: c.code, child: Text('${c.code} ${c.symbol}')))
                  .toList(),
              onChanged: onCurrencyChanged,
            ),
            _AmountChip(
              min: minAmount,
              max: maxAmount,
              onChanged: onAmountChanged,
            ),
            if (showEmployer && employers.isNotEmpty)
              _DropdownFilter<String>(
                label: 'Empleador',
                value:
                    employers.any((e) => e.id == employerId) ? employerId : null,
                items: employers
                    .map((e) =>
                        DropdownMenuItem(value: e.id, child: Text(e.name)))
                    .toList(),
                onChanged: onEmployerChanged,
              ),
            if (showAgent && agents.isNotEmpty)
              _DropdownFilter<String>(
                label: 'Agente',
                value: agents.any((a) => a.id == agentId) ? agentId : null,
                items: agents
                    .map((a) =>
                        DropdownMenuItem(value: a.id, child: Text(a.name)))
                    .toList(),
                onChanged: onAgentChanged,
              ),
            if (hasActiveFilters)
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.clear_all, size: 16),
                label: const Text('Limpiar filtros'),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── _DropdownFilter ─────────────────────────────────────────────────────────

class _DropdownFilter<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownFilter({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 165,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          contentPadding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          border: const OutlineInputBorder(),
          suffixIcon: value != null
              ? GestureDetector(
                  onTap: () => onChanged(null),
                  child: const Icon(Icons.close, size: 16),
                )
              : null,
        ),
        hint: const Text('Todas'),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}

// ── _DateChip ───────────────────────────────────────────────────────────────

class _DateChip extends StatelessWidget {
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final void Function(DateTime?, DateTime?) onChanged;

  const _DateChip({
    required this.dateFrom,
    required this.dateTo,
    required this.onChanged,
  });

  bool get _isActive => dateFrom != null || dateTo != null;

  String get _label {
    String fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
    if (dateFrom != null && dateTo != null) {
      return '${fmt(dateFrom!)} – ${fmt(dateTo!)}';
    }
    if (dateFrom != null) return 'Desde ${fmt(dateFrom!)}';
    if (dateTo != null) return 'Hasta ${fmt(dateTo!)}';
    return 'Fecha';
  }

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(
        Icons.date_range,
        size: 16,
        color: _isActive ? Theme.of(context).colorScheme.onPrimary : null,
      ),
      label: Text(_label),
      selected: _isActive,
      showCheckmark: false,
      deleteIcon: const Icon(Icons.close, size: 14),
      onDeleted: _isActive ? () => onChanged(null, null) : null,
      onSelected: (_) async {
        final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          initialDateRange: dateFrom != null && dateTo != null
              ? DateTimeRange(start: dateFrom!, end: dateTo!)
              : null,
        );
        if (range != null) onChanged(range.start, range.end);
      },
    );
  }
}

// ── _AmountChip ─────────────────────────────────────────────────────────────

class _AmountChip extends StatelessWidget {
  final double? min;
  final double? max;
  final void Function(double?, double?) onChanged;

  const _AmountChip({
    required this.min,
    required this.max,
    required this.onChanged,
  });

  bool get _isActive => min != null || max != null;

  String get _label {
    if (min != null && max != null) {
      return '${min!.toStringAsFixed(0)} – ${max!.toStringAsFixed(0)}';
    }
    if (min != null) return '≥ ${min!.toStringAsFixed(0)}';
    if (max != null) return '≤ ${max!.toStringAsFixed(0)}';
    return 'Monto';
  }

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(
        Icons.attach_money,
        size: 16,
        color: _isActive ? Theme.of(context).colorScheme.onPrimary : null,
      ),
      label: Text(_label),
      selected: _isActive,
      showCheckmark: false,
      deleteIcon: const Icon(Icons.close, size: 14),
      onDeleted: _isActive ? () => onChanged(null, null) : null,
      onSelected: (_) async {
        final result = await showDialog<({double? min, double? max})>(
          context: context,
          builder: (ctx) => _AmountDialog(initialMin: min, initialMax: max),
        );
        if (result != null) onChanged(result.min, result.max);
      },
    );
  }
}

// ── _AmountDialog ────────────────────────────────────────────────────────────

class _AmountDialog extends StatefulWidget {
  final double? initialMin;
  final double? initialMax;

  const _AmountDialog({this.initialMin, this.initialMax});

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;

  @override
  void initState() {
    super.initState();
    _minCtrl = TextEditingController(
        text: widget.initialMin?.toStringAsFixed(2) ?? '');
    _maxCtrl = TextEditingController(
        text: widget.initialMax?.toStringAsFixed(2) ?? '');
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rango de monto'),
      content: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _minCtrl,
              decoration: const InputDecoration(labelText: 'Mínimo'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _maxCtrl,
              decoration: const InputDecoration(labelText: 'Máximo'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            (
              min: double.tryParse(_minCtrl.text),
              max: double.tryParse(_maxCtrl.text),
            ),
          ),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}

// ── Transaction tile ─────────────────────────────────────────────────────────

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
      onTap: () => _showDetailsDialog(context, ref),
      onLongPress: () => _confirmDelete(context, ref),
    );
  }

  Widget _buildExchangeTile(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final agents = ref.watch(exchangeAgentsStreamProvider).valueOrNull ?? [];
    final agent = transaction.agentId != null
        ? agents.where((a) => a.id == transaction.agentId).firstOrNull
        : null;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.secondaryContainer,
        child:
            Icon(Icons.currency_exchange, color: scheme.onSecondaryContainer),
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
            '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'
            '${agent != null ? ' · ${agent.name}' : ''}',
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
      onTap: () => _showDetailsDialog(context, ref),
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

  Future<void> _showDetailsDialog(BuildContext context, WidgetRef ref) async {
    final categories = ref.read(categoriesStreamProvider).valueOrNull ?? [];
    final employers = ref.read(employersStreamProvider).valueOrNull ?? [];
    final agents = ref.read(exchangeAgentsStreamProvider).valueOrNull ?? [];
    final category =
        categories.where((c) => c.id == transaction.categoryId).firstOrNull;
    final employer =
        employers.where((e) => e.id == transaction.employerId).firstOrNull;
    final agent =
        agents.where((a) => a.id == transaction.agentId).firstOrNull;

    final typeLabel = switch (transaction.type) {
      TransactionType.income => 'Ingreso',
      TransactionType.expense => 'Gasto',
      TransactionType.exchange => 'Cambio',
    };

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(transaction.description),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow('Tipo', typeLabel),
              _DetailRow('Monto',
                  '${transaction.currencySymbol}${transaction.amount.toStringAsFixed(2)}'),
              _DetailRow('Moneda', transaction.currency),
              _DetailRow(
                'Método de pago',
                transaction.paymentMethod == PaymentMethod.digital
                    ? 'Digital'
                    : 'Efectivo',
              ),
              _DetailRow('Fecha',
                  '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),
              if (category != null) _DetailRow('Categoría', category.name),
              if (employer != null) _DetailRow('Empleador', employer.name),
              if (agent != null) _DetailRow('Agente', agent.name),
              if (transaction.isExchange) ...[
                _DetailRow('A moneda', transaction.toCurrency ?? ''),
                _DetailRow('A monto',
                    transaction.toAmount?.toStringAsFixed(2) ?? '0'),
              ],
              if (transaction.notes?.isNotEmpty ?? false)
                _DetailRow('Notas', transaction.notes ?? ''),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          TextButton.icon(
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
            onPressed: () {
              Navigator.pop(ctx);
              showDialog(
                context: context,
                builder: (_) =>
                    TransactionFormDialog(transaction: transaction),
              );
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.delete),
            label: const Text('Eliminar'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _confirmDelete(context, ref);
            },
          ),
        ],
      ),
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
      await ref
          .read(transactionsNotifierProvider.notifier)
          .remove(transaction.id);
    }
  }
}

// ── Detail row widget ────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Save Excel dialog ────────────────────────────────────────────────────────

class _SaveExcelDialog extends StatefulWidget {
  final String defaultFileName;
  final String defaultDir;

  const _SaveExcelDialog({
    required this.defaultFileName,
    required this.defaultDir,
  });

  @override
  State<_SaveExcelDialog> createState() => _SaveExcelDialogState();
}

class _SaveExcelDialogState extends State<_SaveExcelDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dirCtrl;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.defaultFileName);
    _dirCtrl = TextEditingController(text: widget.defaultDir);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dirCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDirectory() async {
    setState(() => _picking = true);
    try {
      final dir = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Seleccionar directorio',
        lockParentWindow: true,
      );
      if (dir != null && mounted) {
        setState(() => _dirCtrl.text = dir);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canExport = _dirCtrl.text.trim().isNotEmpty &&
        _nameCtrl.text.trim().isNotEmpty;

    return AlertDialog(
      title: const Text('Exportar a Excel'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _dirCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Directorio de destino',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: _picking ? null : _pickDirectory,
                  child: _picking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Examinar'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del archivo',
                border: OutlineInputBorder(),
                suffixText: '.xlsx',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: canExport
              ? () {
                  final dir = _dirCtrl.text.trim();
                  final name = _nameCtrl.text.trim();
                  final fullName = name.endsWith('.xlsx') ? name : '$name.xlsx';
                  Navigator.pop(context, '$dir\\$fullName');
                }
              : null,
          icon: const Icon(Icons.download),
          label: const Text('Exportar'),
        ),
      ],
    );
  }
}
