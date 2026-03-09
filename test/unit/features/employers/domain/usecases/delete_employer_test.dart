import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';
import 'package:mis_finanzas/features/employers/domain/usecases/delete_employer.dart';

class MockEmployerRepository extends Mock implements EmployerRepository {}

void main() {
  late DeleteEmployer useCase;
  late MockEmployerRepository mockRepository;

  setUp(() {
    mockRepository = MockEmployerRepository();
    useCase = DeleteEmployer(mockRepository);
  });

  test('should call repository delete with the given id', () async {
    when(() => mockRepository.delete(any())).thenAnswer((_) async {});

    await useCase.execute('emp-1');

    verify(() => mockRepository.delete('emp-1')).called(1);
  });
}
