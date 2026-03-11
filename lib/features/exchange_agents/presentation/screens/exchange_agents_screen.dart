import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/providers/exchange_agents_provider.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/widgets/exchange_agent_form_dialog.dart';

class ExchangeAgentsScreen extends ConsumerWidget {
  const ExchangeAgentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentsAsync = ref.watch(exchangeAgentsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Agentes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const ExchangeAgentFormDialog(),
        ),
        tooltip: 'Nuevo agente',
        child: const Icon(Icons.add),
      ),
      body: agentsAsync.when(
        data: (agents) {
          if (agents.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No hay agentes registrados'),
              ),
            );
          }
          return ListView.builder(
            itemCount: agents.length,
            itemBuilder: (context, index) =>
                _AgentTile(agent: agents[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _AgentTile extends ConsumerWidget {
  final ExchangeAgent agent;

  const _AgentTile({required this.agent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        child: Icon(
          Icons.currency_exchange,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
          size: 20,
        ),
      ),
      title: Text(agent.name),
      subtitle: agent.phone != null ? Text(agent.phone!) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => ExchangeAgentFormDialog(agent: agent),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar agente'),
        content: Text('¿Eliminar "${agent.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(exchangeAgentsNotifierProvider.notifier)
          .remove(agent.id);
    }
  }
}
