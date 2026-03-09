import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';
import 'package:mis_finanzas/features/employers/domain/usecases/create_employer.dart';

class MockEmployerRepository extends Mock implements EmployerRepository {}

void main() {
  late CreateEmployer useCase;
  late MockEmployerRepository mockRepository;

  final testEmployer = Employer(
    id: '1',
    name: 'Acme Corp',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockEmployerRepository();
    useCase = CreateEmployer(mockRepository);
    registerFallbackValue(testEmployer);
  });

  test('should call repository create with the given employer', () async {
    when(() => mockRepository.create(any())).thenAnswer((_) async {});

    await useCase.execute(testEmployer);

    verify(() => mockRepository.create(testEmployer)).called(1);
  });
}
