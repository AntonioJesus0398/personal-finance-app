import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';

class CreateEmployer extends UseCase<void, Employer> {
  CreateEmployer(this._repository);
  final EmployerRepository _repository;

  @override
  Future<void> execute(Employer params) => _repository.create(params);
}
