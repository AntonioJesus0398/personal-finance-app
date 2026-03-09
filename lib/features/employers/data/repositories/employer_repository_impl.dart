import 'package:mis_finanzas/features/employers/data/datasources/employer_datasource.dart';
import 'package:mis_finanzas/features/employers/data/models/employer_model.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';

class EmployerRepositoryImpl implements EmployerRepository {
  EmployerRepositoryImpl(this._dataSource);
  final EmployerDataSource _dataSource;

  @override
  Stream<List<Employer>> watchAll() =>
      _dataSource.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList());

  @override
  Future<List<Employer>> getAll() async {
    final rows = await _dataSource.getAll();
    return rows.map((r) => r.toEntity()).toList();
  }

  @override
  Future<void> create(Employer employer) =>
      _dataSource.insert(employer.toCompanion());

  @override
  Future<void> update(Employer employer) =>
      _dataSource.updateRow(employer.toUpdateCompanion());

  @override
  Future<void> delete(String id) => _dataSource.deleteById(id);
}
