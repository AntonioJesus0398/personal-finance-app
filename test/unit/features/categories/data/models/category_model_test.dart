import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/categories/data/models/category_model.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

void main() {
  final createdAt = DateTime(2024, 1, 15);

  group('CategoryModelMapper (toEntity)', () {
    test('maps expense type correctly', () {
      final row = CategoriesTableData(
        id: 'cat-1',
        name: 'Alimentación',
        type: 'expense',
        colorValue: 0xFFE53935,
        icon: 'restaurant',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.id, 'cat-1');
      expect(entity.name, 'Alimentación');
      expect(entity.type, TransactionType.expense);
      expect(entity.colorValue, 0xFFE53935);
      expect(entity.icon, 'restaurant');
      expect(entity.createdAt, createdAt);
    });

    test('maps income type correctly', () {
      final row = CategoriesTableData(
        id: 'cat-2',
        name: 'Salario',
        type: 'income',
        colorValue: 0xFF00897B,
        icon: 'work',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.type, TransactionType.income);
    });

    test('defaults unknown type to expense', () {
      final row = CategoriesTableData(
        id: 'cat-3',
        name: 'Otro',
        type: 'unknown',
        colorValue: 0xFF000000,
        icon: 'help',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.type, TransactionType.expense);
    });
  });

  group('CategoryEntityMapper (toCompanion)', () {
    test('serializes expense type as "expense"', () {
      final category = Category(
        id: 'cat-1',
        name: 'Alimentación',
        type: TransactionType.expense,
        colorValue: 0xFFE53935,
        icon: 'restaurant',
        createdAt: createdAt,
      );

      final companion = category.toCompanion();

      expect(companion.type.value, 'expense');
      expect(companion.id.value, 'cat-1');
      expect(companion.name.value, 'Alimentación');
    });

    test('serializes income type as "income"', () {
      final category = Category(
        id: 'cat-2',
        name: 'Salario',
        type: TransactionType.income,
        colorValue: 0xFF00897B,
        icon: 'work',
        createdAt: createdAt,
      );

      final companion = category.toCompanion();

      expect(companion.type.value, 'income');
    });
  });
}
