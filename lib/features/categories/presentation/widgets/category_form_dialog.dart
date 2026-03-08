import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/presentation/providers/categories_provider.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:uuid/uuid.dart';

/// Available icon options for a category.
const _iconOptions = [
  'restaurant',
  'directions_car',
  'local_hospital',
  'movie',
  'work',
  'attach_money',
  'home',
  'school',
  'shopping_cart',
  'sports_esports',
  'flight',
  'fitness_center',
  'pets',
  'phone_android',
  'local_gas_station',
];

/// Available color options for a category.
const _colorOptions = [
  Color(0xFFE53935),
  Color(0xFFE91E63),
  Color(0xFF9C27B0),
  Color(0xFF3F51B5),
  Color(0xFF1E88E5),
  Color(0xFF00BCD4),
  Color(0xFF00897B),
  Color(0xFF43A047),
  Color(0xFFFDD835),
  Color(0xFFFF9800),
  Color(0xFF795548),
  Color(0xFF607D8B),
];

/// Dialog form to create or edit a category.
/// Pass [category] to edit an existing one; leave null to create.
class CategoryFormDialog extends ConsumerStatefulWidget {
  final Category? category;

  const CategoryFormDialog({super.key, this.category});

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  late TransactionType _type;
  late Color _selectedColor;
  late String _selectedIcon;
  bool _isSaving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final cat = widget.category;
    _nameController = TextEditingController(text: cat?.name ?? '');
    _type = cat?.type ?? TransactionType.expense;
    _selectedColor =
        Color(cat?.colorValue ?? _colorOptions.first.toARGB32());
    _selectedIcon = cat?.icon ?? _iconOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final notifier = ref.read(categoriesNotifierProvider.notifier);

    if (_isEditing) {
      final updated = widget.category!.copyWith(
        name: _nameController.text.trim(),
        type: _type,
        colorValue: _selectedColor.toARGB32(),
        icon: _selectedIcon,
      );
      await notifier.edit(updated);
    } else {
      final now = DateTime.now();
      final category = Category(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        type: _type,
        colorValue: _selectedColor.toARGB32(),
        icon: _selectedIcon,
        createdAt: now,
      );
      await notifier.create(category);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isEditing ? 'Editar categoría' : 'Nueva categoría',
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
                    ],
                    selected: {_type},
                    onSelectionChanged: (v) =>
                        setState(() => _type = v.first),
                  ),
                  const SizedBox(height: 16),

                  // Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      border: OutlineInputBorder(),
                    ),
                    autofocus: true,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 16),

                  // Color picker
                  Text('Color', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _colorOptions.map((color) {
                      final selected = _selectedColor.toARGB32() == color.toARGB32();
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = color),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check,
                                  size: 16, color: Colors.white)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Icon picker
                  Text('Ícono', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _iconOptions.map((iconName) {
                      final selected = _selectedIcon == iconName;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIcon = iconName),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: selected
                                ? _selectedColor
                                : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _iconData(iconName),
                            color: selected
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface,
                            size: 20,
                          ),
                        ),
                      );
                    }).toList(),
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
                        onPressed: _isSaving ? null : _submit,
                        child: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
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
      ),
    );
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
