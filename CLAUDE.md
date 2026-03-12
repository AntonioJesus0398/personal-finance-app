# Mis Finanzas — Claude Instructions

## Project Overview

Personal finance desktop app built with Flutter using Clean Architecture.
Features: transactions (income / expense / exchange), categories, employers,
exchange agents, dashboard with charts, Excel export.

## Key Conventions

- **Code and comments**: Always in English
- **UI text / strings**: Always in Spanish
- **Commits**: `feat(context): message` or `fix(context): message`
- **Branches**: `feat/context/description`

## Architecture Rules

- **Domain layer** must remain pure Dart — no Flutter, no Drift imports
- **Data layer** implements domain contracts — never import presentation
- **Presentation layer** accesses domain only via Riverpod providers
- To swap the database: implement a new `DataSource` class and update `injection.dart`

## Database

- ORM: Drift (SQLite). Current schema version: **6**
- Tables: `CategoriesTable`, `EmployersTable`, `ExchangeAgentsTable`, `TransactionsTable`
- After modifying any Drift table, run:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```
- Bump `schemaVersion` and add an `if (from < N)` block in `onUpgrade`

## File Structure

```
lib/
├── core/                  → Failures, UseCase base, theme, constants
├── features/<name>/
│   ├── domain/            → Entities, repository interfaces, use cases
│   ├── data/              → DataSource interface + Drift impl, models, repo impl
│   └── presentation/      → Riverpod providers, screens, widgets
├── database/              → AppDatabase + Drift tables
└── injection.dart         → All Riverpod providers (DI graph)
```

## Testing Rules

- Write tests for every new feature before or alongside implementation
- Use `mocktail` for mocking (never `mockito`)
- Test file mirrors the source path under `test/unit/` or `test/functional/`

### Unit tests — use cases
Mock the repository interface. Verify the correct method is called.
See `test/unit/features/categories/domain/usecases/` for the pattern.

### Unit tests — model mappers
Instantiate the Drift data class directly and call the extension methods.
Test type parsing, nullable fields, and round-trip consistency.
See `test/unit/features/transactions/data/models/transaction_model_test.dart`.

### Unit tests — datasources
Use `AppDatabase.forTesting(NativeDatabase.memory())` with
`driftRuntimeOptions.dontWarnAboutMultipleDatabases = true` in `setUp`.
Close the DB in `tearDown`. Test insert, getAll, getById, update, delete,
and watchAll for each datasource.
See `test/unit/features/employers/data/datasources/drift_employer_datasource_test.dart`.

### Unit tests — repository implementations
Mock the `DataSource` interface (not the repository). Verify delegation and
that mapper output reaches the caller. Test `NotFoundException` for missing rows.
See `test/unit/features/transactions/data/repositories/transaction_repository_impl_test.dart`.

### Widget tests (functional)
Use `ProviderScope` with `overrides` to inject mock repositories.
Set `tester.view.physicalSize = const Size(1280, 1024)` so the full form fits.
When a form has multiple empty `TextFormField`s, use
`find.byType(TextFormField).first` (or `.at(n)`) instead of
`find.widgetWithText(TextFormField, '')`.
See `test/functional/features/employers/presentation/widgets/employer_form_dialog_test.dart`.

## Platforms

Target: Windows (primary), macOS, Linux, Web (future)

## Dependencies

See `pubspec.yaml`. Do not add new dependencies without confirming first.
