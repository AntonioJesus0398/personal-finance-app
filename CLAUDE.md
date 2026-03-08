# Mis Finanzas — Claude Instructions

## Project Overview

Personal finance desktop app built with Flutter using Clean Architecture.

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

## Code Generation

After modifying any Drift table, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

## Testing Rules

- Write tests for every new feature before or alongside implementation
- Unit tests cover: use cases, repository implementations, model mappers
- Widget tests cover: screens and reusable widgets
- Use `mocktail` for mocking (never `mockito`)
- Use `drift`'s in-memory database for datasource tests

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

## Platforms

Target: Windows (primary), macOS, Linux, Web (future)

## Dependencies

See `pubspec.yaml`. Do not add new dependencies without confirming first.
