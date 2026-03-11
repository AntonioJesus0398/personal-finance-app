import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';
import 'package:mis_finanzas/features/employers/domain/usecases/get_employers.dart';

class MockEmployerRepository extends Mock implements EmployerRepository {}

void main() {
  late GetEmployers useCase;
  late MockEmployerRepository mockRepository;

  final testEmployers = [
    Employer(id: '1', name: 'Acme Corp', createdAt: DateTime(2024)),
    Employer(id: '2', name: 'Globex', createdAt: DateTime(2024)),
  ];

  setUp(() {
    mockRepository = MockEmployerRepository();
    useCase = GetEmployers(mockRepository);
  });

  test('should return list of employers from repository', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => testEmployers);

    final result = await useCase.execute(const NoParams());

    expect(result, testEmployers);
    verify(() => mockRepository.getAll()).called(1);
  });

  test('should return empty list when no employers exist', () async {
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);

    final result = await useCase.execute(const NoParams());

    expect(result, isEmpty);
  });
}
