import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/categories/presentation/widgets/category_form_dialog.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/injection.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

final _existingCategory = Category(
  id: 'cat-1',
  name: 'Alimentación',
  type: TransactionType.expense,
  colorValue: 0xFFE53935,
  icon: 'restaurant',
  createdAt: DateTime(2024),
);

Future<void> pumpDialog(
  WidgetTester tester,
  MockCategoryRepository catRepo, {
  Category? category,
}) async {
  tester.view.physicalSize = const Size(1280, 1024);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  when(() => catRepo.watchAll()).thenAnswer((_) => Stream.value([]));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryRepositoryProvider.overrideWithValue(catRepo),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CategoryFormDialog(category: category),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late MockCategoryRepository mockCatRepo;

  setUp(() {
    mockCatRepo = MockCategoryRepository();
    registerFallbackValue(_existingCategory);
  });

  testWidgets('shows "Nueva categoría" title when creating', (tester) async {
    await pumpDialog(tester, mockCatRepo);
    expect(find.text('Nueva categoría'), findsOneWidget);
    expect(find.text('Crear'), findsOneWidget);
  });

  testWidgets('shows "Editar categoría" title and pre-fills name when editing',
      (tester) async {
    await pumpDialog(tester, mockCatRepo, category: _existingCategory);

    expect(find.text('Editar categoría'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);

    final nameField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Nombre'),
    );
    expect(nameField.controller?.text, 'Alimentación');
  });

  testWidgets('shows validation error when name is empty', (tester) async {
    await pumpDialog(tester, mockCatRepo);

    await tester.ensureVisible(find.text('Crear'));
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    expect(find.text('Campo requerido'), findsOneWidget);
  });

  testWidgets('calls repository create when saving a new category',
      (tester) async {
    when(() => mockCatRepo.create(any())).thenAnswer((_) async {});
    when(() => mockCatRepo.getAll()).thenAnswer((_) async => []);

    await pumpDialog(tester, mockCatRepo);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre'), 'Salud');

    await tester.ensureVisible(find.text('Crear'));
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    verify(() => mockCatRepo.create(any())).called(1);
  });

  testWidgets('calls repository update when saving an edited category',
      (tester) async {
    when(() => mockCatRepo.update(any())).thenAnswer((_) async {});
    when(() => mockCatRepo.getAll()).thenAnswer((_) async => []);

    await pumpDialog(tester, mockCatRepo, category: _existingCategory);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre'), 'Comida');

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    verify(() => mockCatRepo.update(any())).called(1);
  });
}
