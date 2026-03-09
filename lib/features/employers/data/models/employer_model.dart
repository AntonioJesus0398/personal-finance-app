import 'package:drift/drift.dart' show Value;
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';

extension EmployerModelMapper on EmployersTableData {
  Employer toEntity() {
    return Employer(
      id: id,
      name: name,
      createdAt: createdAt,
    );
  }
}

extension EmployerEntityMapper on Employer {
  EmployersTableCompanion toCompanion() {
    return EmployersTableCompanion.insert(
      id: id,
      name: name,
      createdAt: createdAt,
    );
  }

  EmployersTableCompanion toUpdateCompanion() {
    return EmployersTableCompanion(
      id: Value(id),
      name: Value(name),
    );
  }
}
