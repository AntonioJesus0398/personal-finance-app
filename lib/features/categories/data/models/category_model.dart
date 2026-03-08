import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

/// Data Transfer Object that maps between the Drift row and the domain entity.
extension CategoryModelMapper on CategoriesTableData {
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      type: type == 'income' ? TransactionType.income : TransactionType.expense,
      colorValue: colorValue,
      icon: icon,
      createdAt: createdAt,
    );
  }
}

extension CategoryEntityMapper on Category {
  CategoriesTableCompanion toCompanion() {
    return CategoriesTableCompanion.insert(
      id: id,
      name: name,
      type: type == TransactionType.income ? 'income' : 'expense',
      colorValue: colorValue,
      icon: icon,
      createdAt: createdAt,
    );
  }
}
