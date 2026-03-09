import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';

abstract class EmployerRepository {
  Stream<List<Employer>> watchAll();
  Future<List<Employer>> getAll();
  Future<void> create(Employer employer);
  Future<void> update(Employer employer);
  Future<void> delete(String id);
}
