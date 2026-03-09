import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';

class DeleteEmployer extends UseCase<void, String> {
  DeleteEmployer(this._repository);
  final EmployerRepository _repository;

  @override
  Future<void> execute(String params) => _repository.delete(params);
}
