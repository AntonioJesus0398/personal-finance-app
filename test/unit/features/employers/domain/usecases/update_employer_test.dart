import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';
import 'package:mis_finanzas/features/employers/domain/usecases/update_employer.dart';

class MockEmployerRepository extends Mock implements EmployerRepository {}

void main() {
  late UpdateEmployer useCase;
  late MockEmployerRepository mockRepository;

  final testEmployer = Employer(id: '1', name: 'Acme Corp', createdAt: DateTime(2024));

  setUp(() {
    mockRepository = MockEmployerRepository();
    useCase = UpdateEmployer(mockRepository);
    registerFallbackValue(testEmployer);
  });

  test('should call repository update with the given employer', () async {
    when(() => mockRepository.update(any())).thenAnswer((_) async {});

    await useCase.execute(testEmployer);

    verify(() => mockRepository.update(testEmployer)).called(1);
  });
}
