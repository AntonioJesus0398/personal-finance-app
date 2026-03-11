import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/presentation/providers/categories_provider.dart';
import 'package:mis_finanzas/features/employers/presentation/providers/employers_provider.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/providers/exchange_agents_provider.dart';
import 'package:mis_finanzas/injection.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:uuid/uuid.dart';

/// Dialog form to create or edit a transaction.
class TransactionFormDialog extends ConsumerStatefulWidget {
  /// If provided, the form will be in edit mode for this transaction.
  final Transaction? transaction;

  const TransactionFormDialog({
    super.key,
    this.transaction,
  });

  @override
  ConsumerState<TransactionFormDialog> createState() =>
      _TransactionFormDialogState();
}

class _TransactionFormDialogState
    extends ConsumerState<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _toAmountController = TextEditingController();
  final _notesController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  Category? _selectedCategory;
  String? _employerId;
  final _agentNameController = TextEditingController();
  bool _agentNameResolved = false;
  DateTime _selectedDate = DateTime.now();
  Currency _selectedCurrency = kSupportedCurrencies.first;
  Currency _toCurrency = kSupportedCurrencies.length > 1
      ? kSupportedCurrencies[1]
      : kSupportedCurrencies.first;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final t = widget.transaction!;
      _descriptionController.text = t.description;
      _amountController.text = t.amount.toStringAsFixed(2);
      if (t.toAmount != null) {
        _toAmountController.text = t.toAmount!.toStringAsFixed(2);
      }
      _notesController.text = t.notes ?? '';
      _type = t.type;
      _paymentMethod = t.paymentMethod;
      _selectedDate = t.date;
      _selectedCurrency = kSupportedCurrencies
              .firstWhere((c) => c.code == t.currency,
                  orElse: () => kSupportedCurrencies.first);
      if (t.toCurrency != null) {
        _toCurrency = kSupportedCurrencies
            .firstWhere((c) => c.code == t.toCurrency!,
                orElse: () => kSupportedCurrencies[1]);
      }
      _employerId = t.employerId;
      // Agent name will be resolved in _buildForm once agents stream loads
      // Note: _selectedCategory will be set in build() after categories load
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _toAmountController.dispose();
    _notesController.dispose();
    _agentNameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit(List<Category> categories) async {
    if (!_formKey.currentState!.validate()) return;
    if (_type != TransactionType.exchange && _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final now = DateTime.now();

    // Resolve agent: find existing by name (case-insensitive) or create new.
    String? agentId;
    if (_type == TransactionType.exchange) {
      final agentName = _agentNameController.text.trim();
      if (agentName.isNotEmpty) {
        final existingAgents =
            ref.read(exchangeAgentsStreamProvider).valueOrNull ?? [];
        final match = existingAgents
            .where((a) =>
                a.name.toLowerCase() == agentName.toLowerCase())
            .firstOrNull;
        if (match != null) {
          agentId = match.id;
        } else {
          final newAgent = ExchangeAgent(
            id: const Uuid().v4(),
            name: agentName,
            createdAt: now,
          );
          await ref.read(createExchangeAgentProvider).execute(newAgent);
          agentId = newAgent.id;
        }
      }
    }

    final defaultDescription = switch (_type) {
      TransactionType.income => 'Ingreso',
      TransactionType.exchange => 'Cambio',
      _ => 'Gasto',
    };
    final description = _descriptionController.text.trim().isEmpty
        ? defaultDescription
        : _descriptionController.text.trim();

    final transaction = Transaction(
      id: _isEditing ? widget.transaction!.id : const Uuid().v4(),
      description: description,
      amount: double.parse(_amountController.text.trim()),
      currency: _selectedCurrency.code,
      type: _type,
      paymentMethod: _paymentMethod,
      categoryId: _type == TransactionType.exchange
          ? null
          : _selectedCategory!.id,
      date: _selectedDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: _isEditing ? widget.transaction!.createdAt : now,
      updatedAt: now,
      toCurrency:
          _type == TransactionType.exchange ? _toCurrency.code : null,
      toAmount: _type == TransactionType.exchange
          ? double.parse(_toAmountController.text.trim())
          : null,
      employerId: _employerId,
      agentId: agentId,
    );

    final notifier = ref.read(transactionsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.updateTransaction(transaction);
    } else {
      await notifier.create(transaction);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final agents = ref.watch(exchangeAgentsStreamProvider).valueOrNull ?? [];

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: categoriesAsync.when(
            data: (categories) => _buildForm(context, categories, agents),
            loading: () => const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Error cargando categorías: $e'),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<Category> allCategories,
      List<ExchangeAgent> agents) {
    // Pre-fill agent name for edit mode once agents are loaded
    if (_isEditing && !_agentNameResolved && agents.isNotEmpty) {
      final originalAgentId = widget.transaction!.agentId;
      if (originalAgentId != null) {
        final agent =
            agents.where((a) => a.id == originalAgentId).firstOrNull;
        if (agent != null) _agentNameController.text = agent.name;
      }
      _agentNameResolved = true;
    } else if (!_agentNameResolved && !_isEditing) {
      _agentNameResolved = true;
    }

    // Pre-fill category when editing
    if (_isEditing && _selectedCategory == null && widget.transaction!.categoryId != null) {
      try {
        _selectedCategory = allCategories
            .firstWhere((c) => c.id == widget.transaction!.categoryId);
      } catch (e) {
        // Category not found, leave as null
      }
    }

    final filteredCategories =
        allCategories.where((c) => c.type == _type).toList();
    final isExchange = _type == TransactionType.exchange;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Editar transacción' : 'Nueva transacción',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            // Type toggle
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Gasto'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Ingreso'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TransactionType.exchange,
                  label: Text('Cambio'),
                  icon: Icon(Icons.currency_exchange),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (value) => setState(() {
                _type = value.first;
                _selectedCategory = null;
                _employerId = null;
                _agentNameController.clear();
              }),
            ),
            const SizedBox(height: 12),

            // Payment method toggle
            SegmentedButton<PaymentMethod>(
              segments: const [
                ButtonSegment(
                  value: PaymentMethod.cash,
                  label: Text('Efectivo'),
                  icon: Icon(Icons.payments),
                ),
                ButtonSegment(
                  value: PaymentMethod.digital,
                  label: Text('Digital'),
                  icon: Icon(Icons.credit_card),
                ),
              ],
              selected: {_paymentMethod},
              onSelectionChanged: (value) =>
                  setState(() => _paymentMethod = value.first),
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),

            // Amount fields — exchange shows two rows, otherwise one
            if (isExchange) ...[
              _CurrencyAmountRow(
                label: 'De',
                selectedCurrency: _selectedCurrency,
                amountController: _amountController,
                onCurrencyChanged: (c) =>
                    setState(() => _selectedCurrency = c),
              ),
              const SizedBox(height: 12),
              _CurrencyAmountRow(
                label: 'A',
                selectedCurrency: _toCurrency,
                amountController: _toAmountController,
                onCurrencyChanged: (c) => setState(() => _toCurrency = c),
              ),
            ] else
              _CurrencyAmountRow(
                selectedCurrency: _selectedCurrency,
                amountController: _amountController,
                onCurrencyChanged: (c) =>
                    setState(() => _selectedCurrency = c),
              ),
            const SizedBox(height: 12),

            // Agent text field with autocomplete — only for exchange type
            if (isExchange) ...[
              Autocomplete<ExchangeAgent>(
                key: ValueKey('agent_$_agentNameResolved'),
                initialValue:
                    TextEditingValue(text: _agentNameController.text),
                optionsBuilder: (textEditingValue) {
                  final query = textEditingValue.text.toLowerCase();
                  if (query.isEmpty) return agents;
                  return agents.where(
                      (a) => a.name.toLowerCase().contains(query));
                },
                displayStringForOption: (a) => a.name,
                fieldViewBuilder:
                    (context, controller, focusNode, onSubmit) {
                  controller.addListener(
                      () => _agentNameController.text = controller.text);
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: 'Agente (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  );
                },
                onSelected: (agent) {
                  _agentNameController.text = agent.name;
                },
              ),
              const SizedBox(height: 12),
            ],

            // Category — hidden for exchanges
            if (!isExchange) ...[
              DropdownButtonFormField<Category>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: filteredCategories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (c) => setState(() {
                  _selectedCategory = c;
                  if (c?.id != 'cat-salary') _employerId = null;
                }),
                validator: (v) =>
                    v == null ? 'Selecciona una categoría' : null,
              ),
              // Employer dropdown — only for salary category
              if (_selectedCategory?.id == 'cat-salary') ...[
                const SizedBox(height: 12),
                _EmployerDropdown(
                  selectedEmployerId: _employerId,
                  onChanged: (id) => setState(() => _employerId = id),
                ),
              ],
              const SizedBox(height: 12),
            ],

            // Date picker
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  '${_selectedDate.day.toString().padLeft(2, '0')}/'
                  '${_selectedDate.month.toString().padLeft(2, '0')}/'
                  '${_selectedDate.year}',
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _isSaving ? null : () => _submit(allCategories),
                  child: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable currency selector + amount field row.
class _CurrencyAmountRow extends StatelessWidget {
  final String? label;
  final Currency selectedCurrency;
  final TextEditingController amountController;
  final ValueChanged<Currency> onCurrencyChanged;

  const _CurrencyAmountRow({
    this.label,
    required this.selectedCurrency,
    required this.amountController,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label!,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 155,
              child: DropdownButtonFormField<Currency>(
                initialValue: selectedCurrency,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Moneda',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                ),
                items: kSupportedCurrencies
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(
                          '${c.code} ${c.symbol}',
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (c) {
                  if (c != null) onCurrencyChanged(c);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: amountController,
                decoration: InputDecoration(
                  labelText: 'Monto',
                  border: const OutlineInputBorder(),
                  prefixText: '${selectedCurrency.symbol} ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Campo requerido';
                  final n = double.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Ingresa un monto válido';
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}


/// Employer dropdown shown for salary transactions.
class _EmployerDropdown extends ConsumerWidget {
  final String? selectedEmployerId;
  final ValueChanged<String?> onChanged;

  const _EmployerDropdown({
    required this.selectedEmployerId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employersAsync = ref.watch(employersStreamProvider);

    return employersAsync.when(
      data: (employers) {
        if (employers.isEmpty) return const SizedBox.shrink();

        final selected = employers.any((e) => e.id == selectedEmployerId)
            ? selectedEmployerId
            : null;

        return DropdownButtonFormField<String?>(
          initialValue: selected,
          decoration: const InputDecoration(
            labelText: 'Empleador (opcional)',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('— Ninguno —')),
            ...employers.map(
              (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
            ),
          ],
          onChanged: onChanged,
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}
