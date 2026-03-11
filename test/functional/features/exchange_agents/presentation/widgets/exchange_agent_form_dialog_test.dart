import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'package:mis_finanzas/features/exchange_agents/presentation/widgets/exchange_agent_form_dialog.dart';
import 'package:mis_finanzas/injection.dart';

class MockExchangeAgentRepository extends Mock
    implements ExchangeAgentRepository {}

void main() {
  late MockExchangeAgentRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(
        ExchangeAgent(id: '', name: '', createdAt: DateTime(2024)));
  });

  setUp(() {
    mockRepository = MockExchangeAgentRepository();
    when(() => mockRepository.watchAll()).thenAnswer((_) => Stream.value([]));
    when(() => mockRepository.getAll()).thenAnswer((_) async => []);
    when(() => mockRepository.create(any())).thenAnswer((_) async {});
    when(() => mockRepository.update(any())).thenAnswer((_) async {});
  });

  Widget buildDialog({ExchangeAgent? agent}) {
    return ProviderScope(
      overrides: [
        exchangeAgentRepositoryProvider.overrideWithValue(mockRepository),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => ExchangeAgentFormDialog(agent: agent),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows "Nuevo agente" title when creating', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildDialog());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo agente'), findsOneWidget);
  });

  testWidgets('shows "Editar agente" title with prefilled name when editing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final agent = ExchangeAgent(
        id: '1', name: 'Juan', phone: '555-1234', createdAt: DateTime(2024));
    await tester.pumpWidget(buildDialog(agent: agent));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Editar agente'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Juan'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '555-1234'), findsOneWidget);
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

  testWidgets('calls repository create when saving a new agent',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildDialog());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Nuevo Agente');
    await tester.ensureVisible(find.text('Crear'));
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    verify(() => mockRepository.create(any())).called(1);
  });

  testWidgets('calls repository update when saving an edited agent',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final agent =
        ExchangeAgent(id: '1', name: 'Juan', createdAt: DateTime(2024));
    await tester.pumpWidget(buildDialog(agent: agent));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Juan'), 'Juan Editado');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    verify(() => mockRepository.update(any())).called(1);
  });
}
