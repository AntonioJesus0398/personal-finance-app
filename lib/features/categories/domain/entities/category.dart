import 'package:equatable/equatable.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

/// Core domain entity representing a transaction category.
class Category extends Equatable {
  final String id;
  final String name;
  final TransactionType type;
  final int colorValue;
  final String icon;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    required this.icon,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? name,
    TransactionType? type,
    int? colorValue,
    String? icon,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object> get props => [id, name, type, colorValue, icon, createdAt];
}
