import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';

class GetEmployers extends UseCase<List<Employer>, NoParams> {
  GetEmployers(this._repository);
  final EmployerRepository _repository;

  @override
  Future<List<Employer>> execute(NoParams params) => _repository.getAll();
}
