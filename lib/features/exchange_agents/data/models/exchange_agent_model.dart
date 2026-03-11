import 'package:drift/drift.dart' show Value;
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/exchange_agents/domain/entities/exchange_agent.dart';

extension ExchangeAgentModelMapper on ExchangeAgentsTableData {
  ExchangeAgent toEntity() => ExchangeAgent(
        id: id,
        name: name,
        phone: phone,
        createdAt: createdAt,
      );
}

extension ExchangeAgentEntityMapper on ExchangeAgent {
  ExchangeAgentsTableCompanion toCompanion() =>
      ExchangeAgentsTableCompanion.insert(
        id: id,
        name: name,
        phone: Value(phone),
        createdAt: createdAt,
      );

  ExchangeAgentsTableCompanion toUpdateCompanion() =>
      ExchangeAgentsTableCompanion(
        id: Value(id),
        name: Value(name),
        phone: Value(phone),
      );
}
