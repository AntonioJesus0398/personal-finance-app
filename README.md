# Mis Finanzas

A cross-platform personal finance management desktop application built with Flutter.

## Features

- Record income and expense transactions
- Categorize transactions
- Dashboard with financial summary
- Charts and reports *(coming soon)*
- Export to Excel *(coming soon)*
- Local SQLite database (no cloud required)

## Tech Stack

| Layer | Technology |
|---|---|
| UI Framework | Flutter 3.x |
| State Management | Riverpod |
| Database | Drift (SQLite) |
| Navigation | GoRouter |
| Charts | fl_chart |
| Excel Export | excel |

## Architecture

Clean Architecture with Repository Pattern:

```
lib/
├── core/                   → Shared utilities, theme, base classes
├── features/
│   ├── transactions/
│   │   ├── domain/         → Entities, repository contracts, use cases
│   │   ├── data/           → Drift datasources, repository implementations
│   │   └── presentation/   → Riverpod providers, screens, widgets
│   ├── categories/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   └── dashboard/
│       └── presentation/
├── database/               → Drift database definition and tables
└── injection.dart          → Dependency injection via Riverpod providers
```

The database layer is fully swappable — to migrate to a different database, implement a new `DataSource` class and update `injection.dart`.

## Getting Started

### Prerequisites

- Flutter SDK >= 3.7.0
- Visual Studio 2022 with "Desktop development with C++" workload (Windows)

### Setup

```bash
# Install dependencies
flutter pub get

# Generate Drift code
dart run build_runner build

# Run on Windows
flutter run -d windows

# Run on macOS
flutter run -d macos

# Run on Linux
flutter run -d linux
```

## Testing

```bash
# Unit tests
flutter test test/unit/

# Functional (widget) tests
flutter test test/functional/

# All tests with coverage
flutter test --coverage

# E2E tests
flutter test integration_test/
```

## Development

### Conventions

- **Code and comments**: English
- **UI language**: Spanish
- **Commit format**: `feat(context): message` / `fix(context): message`
- **Branch format**: `feat/context/description`

### Adding a new feature

1. Define entities in `domain/entities/`
2. Define repository contract in `domain/repositories/`
3. Implement use cases in `domain/usecases/`
4. Implement datasource in `data/datasources/`
5. Implement repository in `data/repositories/`
6. Register providers in `injection.dart`
7. Build UI in `presentation/`
8. Write tests for each layer

### Regenerate database code

```bash
dart run build_runner build --delete-conflicting-outputs
```

## License

Private — all rights reserved.
