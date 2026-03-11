import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/exchange_agents/data/models/exchange_agent_model.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';

void main() {
  final createdAt = DateTime(2024, 6, 1);

  group('ExchangeAgentModelMapper (toEntity)', () {
    test('maps all fields including phone', () {
      final row = ExchangeAgentsTableData(
        id: 'ag-1',
        name: 'Juan',
        phone: '555-1234',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.id, 'ag-1');
      expect(entity.name, 'Juan');
      expect(entity.phone, '555-1234');
      expect(entity.createdAt, createdAt);
    });

    test('maps null phone correctly', () {
      final row = ExchangeAgentsTableData(
        id: 'ag-2',
        name: 'María',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.phone, isNull);
    });
  });

  group('ExchangeAgentEntityMapper (toCompanion)', () {
    test('includes phone when present', () {
      final agent = ExchangeAgent(
        id: 'ag-1',
        name: 'Juan',
        phone: '555-1234',
        createdAt: createdAt,
      );

      final companion = agent.toCompanion();

      expect(companion.id.value, 'ag-1');
      expect(companion.name.value, 'Juan');
      expect(companion.phone.value, '555-1234');
      expect(companion.createdAt.value, createdAt);
    });

    test('phone Value is null when agent has no phone', () {
      final agent = ExchangeAgent(
        id: 'ag-2',
        name: 'María',
        createdAt: createdAt,
      );

      final companion = agent.toCompanion();

      expect(companion.phone.value, isNull);
    });
  });

  group('ExchangeAgentEntityMapper (toUpdateCompanion)', () {
    test('produces update companion with id, name, phone', () {
      final agent = ExchangeAgent(
        id: 'ag-1',
        name: 'Juan Editado',
        phone: '555-9999',
        createdAt: createdAt,
      );

      final companion = agent.toUpdateCompanion();

      expect(companion.id.value, 'ag-1');
      expect(companion.name.value, 'Juan Editado');
      expect(companion.phone.value, '555-9999');
      expect(companion.createdAt.present, isFalse);
    });

    test('update companion preserves null phone', () {
      final agent = ExchangeAgent(
        id: 'ag-2',
        name: 'María',
        createdAt: createdAt,
      );

      final companion = agent.toUpdateCompanion();

      expect(companion.phone.present, isTrue);
      expect(companion.phone.value, isNull);
    });
  });
}
