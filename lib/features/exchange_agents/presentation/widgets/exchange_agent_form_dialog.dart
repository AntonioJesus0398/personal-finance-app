import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/providers/exchange_agents_provider.dart';
import 'package:uuid/uuid.dart';

class ExchangeAgentFormDialog extends ConsumerStatefulWidget {
  final ExchangeAgent? agent;

  const ExchangeAgentFormDialog({super.key, this.agent});

  @override
  ConsumerState<ExchangeAgentFormDialog> createState() =>
      _ExchangeAgentFormDialogState();
}

class _ExchangeAgentFormDialogState
    extends ConsumerState<ExchangeAgentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  bool _isSaving = false;

  bool get _isEditing => widget.agent != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.agent?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.agent?.phone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final phone = _phoneCtrl.text.trim();
    final notifier = ref.read(exchangeAgentsNotifierProvider.notifier);

    if (_isEditing) {
      await notifier.edit(widget.agent!.copyWith(
        name: _nameCtrl.text.trim(),
        phone: phone.isEmpty ? null : phone,
      ));
    } else {
      await notifier.create(ExchangeAgent(
        id: const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        phone: phone.isEmpty ? null : phone,
        createdAt: DateTime.now(),
      ));
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEditing ? 'Editar agente' : 'Nuevo agente',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 24),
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
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Guardar' : 'Crear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
