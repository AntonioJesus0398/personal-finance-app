import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/employers/domain/repositories/employer_repository.dart';
import 'package:mis_finanzas/features/employers/presentation/widgets/employer_form_dialog.dart';
import 'package:mis_finanzas/injection.dart';

class MockEmployerRepository extends Mock implements EmployerRepository {}

void main() {
  late MockEmployerRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(Employer(id: '', name: '', createdAt: DateTime(2024)));
  });

  setUp(() {
    mockRepository = MockEmployerRepository();
    when(() => mockRepository.watchAll()).thenAnswer((_) => Stream.value([]));
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);
    when(() => mockRepository.create(any())).thenAnswer((_) async {});
    when(() => mockRepository.update(any())).thenAnswer((_) async {});
  });

  Widget buildDialog({Employer? employer}) {
    return ProviderScope(
      overrides: [
        employerRepositoryProvider.overrideWithValue(mockRepository),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => EmployerFormDialog(employer: employer),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows "Nuevo empleador" title when creating', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildDialog());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo empleador'), findsOneWidget);
  });

  testWidgets('shows "Editar empleador" title when editing', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final employer = Employer(id: '1', name: 'Acme', createdAt: DateTime(2024));
    await tester.pumpWidget(buildDialog(employer: employer));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Editar empleador'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Acme'), findsOneWidget);
  });

  testWidgets('shows validation error when name is empty', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildDialog());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.text('Campo requerido'), findsOneWidget);
  });

  testWidgets('calls repository create when saving a new employer',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildDialog());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, ''), 'MiEmpresa');
    await tester.ensureVisible(find.text('Crear'));
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    verify(() => mockRepository.create(any())).called(1);
  });
}
