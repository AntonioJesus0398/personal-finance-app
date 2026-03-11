import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/categories/domain/repositories/category_repository.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';
import 'package:mis_finanzas/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mis_finanzas/features/transactions/presentation/widgets/transaction_form_dialog.dart';
import 'package:mis_finanzas/injection.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

class MockCategoryRepository extends Mock implements CategoryRepository {}

final _testCategories = [
  Category(
    id: 'cat-food',
    name: 'Alimentación',
    type: TransactionType.expense,
    colorValue: 0xFFE53935,
    icon: 'restaurant',
    createdAt: DateTime(2024),
  ),
  Category(
    id: 'cat-salary',
    name: 'Salario',
    type: TransactionType.income,
    colorValue: 0xFF00897B,
    icon: 'work',
    createdAt: DateTime(2024),
  ),
];

/// Pumps the [TransactionFormDialog] with a tall viewport so all fields fit.
Future<void> pumpDialog(
  WidgetTester tester, {
  required MockTransactionRepository txRepo,
  required MockCategoryRepository catRepo,
}) async {
  tester.view.physicalSize = const Size(1280, 1024);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        transactionRepositoryProvider.overrideWithValue(txRepo),
        categoryRepositoryProvider.overrideWithValue(catRepo),
      ],
      child: const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: TransactionFormDialog())),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late MockTransactionRepository mockTxRepo;
  late MockCategoryRepository mockCatRepo;

  setUp(() {
    mockTxRepo = MockTransactionRepository();
    mockCatRepo = MockCategoryRepository();

    when(() => mockCatRepo.watchAll())
        .thenAnswer((_) => Stream.value(_testCategories));
    when(() => mockTxRepo.watchAll()).thenAnswer((_) => Stream.value([]));

    registerFallbackValue(
      Transaction(
        id: 'x',
        description: 'x',
        amount: 1,
        type: TransactionType.expense,
        categoryId: 'cat-food',
        date: DateTime(2024),
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      ),
    );
  });

  testWidgets('renders all form fields', (tester) async {
    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    expect(find.text('Nueva transacción'), findsOneWidget);
    expect(find.text('Gasto'), findsOneWidget);
    expect(find.text('Ingreso'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Descripción (opcional)'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Monto'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('shows validation error when description is empty',
      (tester) async {
    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Campo requerido'), findsWidgets);
  });

  testWidgets('shows validation error when amount is invalid', (tester) async {
    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Descripción (opcional)'), 'Test');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Monto'), '-5');

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa un monto válido'), findsOneWidget);
  });

  testWidgets('filters categories by selected type', (tester) async {
    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    // Default type is expense — only expense categories should appear
    await tester.tap(find.byType(DropdownButtonFormField<Category>));
    await tester.pumpAndSettle();

    expect(find.text('Alimentación'), findsWidgets);
    expect(find.text('Salario'), findsNothing);
  });

  testWidgets('switches category options when type changes', (tester) async {
    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    await tester.tap(find.text('Ingreso'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<Category>));
    await tester.pumpAndSettle();

    expect(find.text('Salario'), findsWidgets);
    expect(find.text('Alimentación'), findsNothing);
  });

  testWidgets('submits form and calls repository create', (tester) async {
    when(() => mockTxRepo.create(any())).thenAnswer((_) async {});
    when(() => mockTxRepo.getAll()).thenAnswer((_) async => []);

    await pumpDialog(tester, txRepo: mockTxRepo, catRepo: mockCatRepo);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Descripción (opcional)'), 'Supermercado');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Monto'), '75.50');

    // Select a category
    await tester.tap(find.byType(DropdownButtonFormField<Category>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    verify(() => mockTxRepo.create(any())).called(1);
  });
}
