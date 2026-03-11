import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'features/categories/data/datasources/category_datasource.dart';
import 'features/categories/data/datasources/drift_category_datasource.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/categories/domain/usecases/create_category.dart';
import 'features/categories/domain/usecases/delete_category.dart';
import 'features/categories/domain/usecases/get_categories.dart';
import 'features/categories/domain/usecases/update_category.dart';
import 'features/employers/data/datasources/drift_employer_datasource.dart';
import 'features/employers/data/datasources/employer_datasource.dart';
import 'features/employers/data/repositories/employer_repository_impl.dart';
import 'features/employers/domain/repositories/employer_repository.dart';
import 'features/employers/domain/usecases/create_employer.dart';
import 'features/employers/domain/usecases/delete_employer.dart';
import 'features/employers/domain/usecases/get_employers.dart';
import 'features/employers/domain/usecases/update_employer.dart';
import 'features/exchange_agents/data/datasources/drift_exchange_agent_datasource.dart';
import 'features/exchange_agents/data/datasources/exchange_agent_datasource.dart';
import 'features/exchange_agents/data/repositories/exchange_agent_repository_impl.dart';
import 'features/exchange_agents/domain/repositories/exchange_agent_repository.dart';
import 'features/exchange_agents/domain/usecases/create_exchange_agent.dart';
import 'features/exchange_agents/domain/usecases/delete_exchange_agent.dart';
import 'features/exchange_agents/domain/usecases/get_exchange_agents.dart';
import 'features/exchange_agents/domain/usecases/update_exchange_agent.dart';
import 'features/transactions/data/datasources/drift_transaction_datasource.dart';
import 'features/transactions/data/datasources/transaction_datasource.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/domain/repositories/transaction_repository.dart';
import 'features/transactions/domain/usecases/create_transaction.dart';
import 'features/transactions/domain/usecases/delete_transaction.dart';
import 'features/transactions/domain/usecases/get_transactions.dart';

// ── Database ──────────────────────────────────────────────────────────────────

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ── Data sources ──────────────────────────────────────────────────────────────

final transactionDataSourceProvider = Provider<TransactionDataSource>((ref) {
  return DriftTransactionDataSource(ref.read(databaseProvider));
});

final categoryDataSourceProvider = Provider<CategoryDataSource>((ref) {
  return DriftCategoryDataSource(ref.read(databaseProvider));
});

final employerDataSourceProvider = Provider<EmployerDataSource>((ref) {
  return DriftEmployerDataSource(ref.read(databaseProvider));
});

// ── Repositories ──────────────────────────────────────────────────────────────

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(ref.read(transactionDataSourceProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.read(categoryDataSourceProvider));
});

final employerRepositoryProvider = Provider<EmployerRepository>((ref) {
  return EmployerRepositoryImpl(ref.read(employerDataSourceProvider));
});

// ── Use cases ─────────────────────────────────────────────────────────────────

final getTransactionsProvider = Provider<GetTransactions>((ref) {
  return GetTransactions(ref.read(transactionRepositoryProvider));
});

final createTransactionProvider = Provider<CreateTransaction>((ref) {
  return CreateTransaction(ref.read(transactionRepositoryProvider));
});

final deleteTransactionProvider = Provider<DeleteTransaction>((ref) {
  return DeleteTransaction(ref.read(transactionRepositoryProvider));
});

final getCategoriesProvider = Provider<GetCategories>((ref) {
  return GetCategories(ref.read(categoryRepositoryProvider));
});

final createCategoryProvider = Provider<CreateCategory>((ref) {
  return CreateCategory(ref.read(categoryRepositoryProvider));
});

final updateCategoryProvider = Provider<UpdateCategory>((ref) {
  return UpdateCategory(ref.read(categoryRepositoryProvider));
});

final deleteCategoryProvider = Provider<DeleteCategory>((ref) {
  return DeleteCategory(ref.read(categoryRepositoryProvider));
});

final getEmployersProvider = Provider<GetEmployers>((ref) {
  return GetEmployers(ref.read(employerRepositoryProvider));
});

final createEmployerProvider = Provider<CreateEmployer>((ref) {
  return CreateEmployer(ref.read(employerRepositoryProvider));
});

final updateEmployerProvider = Provider<UpdateEmployer>((ref) {
  return UpdateEmployer(ref.read(employerRepositoryProvider));
});

final deleteEmployerProvider = Provider<DeleteEmployer>((ref) {
  return DeleteEmployer(ref.read(employerRepositoryProvider));
});

final exchangeAgentDataSourceProvider = Provider<ExchangeAgentDataSource>((ref) {
  return DriftExchangeAgentDataSource(ref.read(databaseProvider));
});

final exchangeAgentRepositoryProvider = Provider<ExchangeAgentRepository>((ref) {
  return ExchangeAgentRepositoryImpl(ref.read(exchangeAgentDataSourceProvider));
});

final getExchangeAgentsProvider = Provider<GetExchangeAgents>((ref) {
  return GetExchangeAgents(ref.read(exchangeAgentRepositoryProvider));
});

final createExchangeAgentProvider = Provider<CreateExchangeAgent>((ref) {
  return CreateExchangeAgent(ref.read(exchangeAgentRepositoryProvider));
});

final updateExchangeAgentProvider = Provider<UpdateExchangeAgent>((ref) {
  return UpdateExchangeAgent(ref.read(exchangeAgentRepositoryProvider));
});

final deleteExchangeAgentProvider = Provider<DeleteExchangeAgent>((ref) {
  return DeleteExchangeAgent(ref.read(exchangeAgentRepositoryProvider));
});
