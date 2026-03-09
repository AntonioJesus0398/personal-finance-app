import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/presentation/providers/employers_provider.dart';
import 'package:mis_finanzas/features/employers/presentation/widgets/employer_form_dialog.dart';

class EmployersScreen extends ConsumerWidget {
  const EmployersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employersAsync = ref.watch(employersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Empleadores')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const EmployerFormDialog(),
        ),
        tooltip: 'Nuevo empleador',
        child: const Icon(Icons.add),
      ),
      body: employersAsync.when(
        data: (employers) {
          if (employers.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No hay empleadores registrados'),
              ),
            );
          }
          return ListView.builder(
            itemCount: employers.length,
            itemBuilder: (context, index) =>
                _EmployerTile(employer: employers[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _EmployerTile extends ConsumerWidget {
  final Employer employer;

  const _EmployerTile({required this.employer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          Icons.business,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          size: 20,
        ),
      ),
      title: Text(employer.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => EmployerFormDialog(employer: employer),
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
        title: const Text('Eliminar empleador'),
        content: Text('¿Eliminar "${employer.name}"?'),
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
          .read(employersNotifierProvider.notifier)
          .remove(employer.id);
    }
  }
}
