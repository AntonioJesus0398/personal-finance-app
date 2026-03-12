# Mis Finanzas

A cross-platform personal finance management desktop application built with Flutter.

## Features

- Record income, expense, and currency exchange transactions
- Multi-currency support with from/to currency on exchanges
- Categorize transactions (expense and income categories)
- Manage employers and link them to salary transactions
- Manage exchange agents and link them to exchange transactions
  - Autocomplete field: creates a new agent if the name doesn't exist yet
- Filter transactions by type, category, date range, employer, and agent
- Dashboard with financial summary, balance, and charts
- Export transactions to Excel
- Local SQLite database — no cloud, no account required
- Cash / digital payment method tracking
- Optional description with type-based defaults (Gasto / Ingreso / Cambio)

## Tech Stack

| Layer | Technology |
|---|---|
| UI Framework | Flutter 3.x |
| State Management | Riverpod |
| Database | Drift (SQLite) |
| Navigation | GoRouter |
| Charts | fl_chart |
| Excel Export | excel |
| ID generation | uuid |

## Architecture

Clean Architecture with Repository Pattern. Each feature is self-contained:

```
lib/
├── core/                   → Shared utilities, theme, base classes, error types
├── features/
│   ├── transactions/
│   │   ├── domain/         → Entity, repository contract, use cases
│   │   ├── data/           → Drift datasource, repository implementation, mapper
│   │   └── presentation/   → Riverpod providers, screen, form dialog
│   ├── categories/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   ├── employers/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   ├── exchange_agents/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   └── dashboard/
│       └── presentation/
├── database/               → AppDatabase (Drift) + table definitions
└── injection.dart          → Dependency injection via Riverpod providers
```

The database layer is fully swappable — to migrate to a different database,
implement a new `DataSource` class and update `injection.dart`.

Current schema version: **6**

## Getting Started

### Prerequisites

- Flutter SDK >= 3.7.0
- Visual Studio 2022 with "Desktop development with C++" workload (Windows)

### Setup

```bash
# Install dependencies
flutter pub get

# Generate Drift code
dart run build_runner build --delete-conflicting-outputs

# Run on Windows
flutter run -d windows

# Run on macOS
flutter run -d macos
```

## Testing

```bash
# Unit tests (use cases, mappers, datasources, repository impls)
flutter test test/unit/

# Functional tests (widget tests for forms and screens)
flutter test test/functional/

# All tests
flutter test

# With coverage report
flutter test --coverage
```

153 tests as of the last update.

## Development

### Conventions

- **Code and comments**: English
- **UI language**: Spanish
- **Commit format**: `feat(context): message` / `fix(context): message`
- **Branch format**: `feat/context/description`

### Adding a new feature

1. Define entity in `domain/entities/` (extend `Equatable`)
2. Define repository contract in `domain/repositories/`
3. Implement use cases in `domain/usecases/` (one per file)
4. Define Drift table in `database/tables/` and add it to `AppDatabase`
5. Bump `schemaVersion` and add migration in `app_database.dart`
6. Run `dart run build_runner build --delete-conflicting-outputs`
7. Implement datasource interface and Drift implementation
8. Implement mapper extensions (`toEntity`, `toCompanion`, `toUpdateCompanion`)
9. Implement repository in `data/repositories/`
10. Register providers in `injection.dart`
11. Build UI in `presentation/` (providers → screen → widgets)
12. Write tests for each layer (see Testing Rules in `CLAUDE.md`)

### Regenerate database code

```bash
dart run build_runner build --delete-conflicting-outputs
```

## License

Private — all rights reserved.
