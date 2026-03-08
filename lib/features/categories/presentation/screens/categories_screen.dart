import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/presentation/providers/categories_provider.dart';
import 'package:mis_finanzas/features/categories/presentation/widgets/category_form_dialog.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const CategoryFormDialog(),
        ),
        tooltip: 'Nueva categoría',
        child: const Icon(Icons.add),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(child: Text('No hay categorías registradas'));
          }

          final expenses =
              categories.where((c) => c.type == TransactionType.expense).toList();
          final incomes =
              categories.where((c) => c.type == TransactionType.income).toList();

          return ListView(
            children: [
              if (expenses.isNotEmpty) ...[
                _SectionHeader(label: 'Gastos', count: expenses.length),
                ...expenses.map((c) => _CategoryTile(category: c)),
              ],
              if (incomes.isNotEmpty) ...[
                _SectionHeader(label: 'Ingresos', count: incomes.length),
                ...incomes.map((c) => _CategoryTile(category: c)),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;

  const _SectionHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 8),
          Chip(
            label: Text('$count'),
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  final Category category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(category.colorValue);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(_iconData(category.icon), color: color, size: 20),
      ),
      title: Text(category.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => CategoryFormDialog(category: category),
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
        title: const Text('Eliminar categoría'),
        content: Text(
          '¿Eliminar "${category.name}"? Las transacciones asociadas perderán su categoría.',
        ),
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
      await ref.read(categoriesNotifierProvider.notifier).remove(category.id);
    }
  }

  IconData _iconData(String name) {
    const map = <String, IconData>{
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'local_hospital': Icons.local_hospital,
      'movie': Icons.movie,
      'work': Icons.work,
      'attach_money': Icons.attach_money,
      'home': Icons.home,
      'school': Icons.school,
      'shopping_cart': Icons.shopping_cart,
      'sports_esports': Icons.sports_esports,
      'flight': Icons.flight,
      'fitness_center': Icons.fitness_center,
      'pets': Icons.pets,
      'phone_android': Icons.phone_android,
      'local_gas_station': Icons.local_gas_station,
    };
    return map[name] ?? Icons.category;
  }
}
