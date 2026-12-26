# Phase 1 – Application architecture

## Canonical structure

- `app/`: application composition root.
- `core/di/`: Riverpod dependency registration.
- `core/database/`: SQLite connection and schema lifecycle.
- `core/errors/`: expected application exception types.
- `core/logging/`: logging abstraction and developer-console implementation.
- `core/services/`: application-wide startup orchestration.
- `features/<feature>/domain/`: feature contracts and domain models.
- `features/<feature>/data/`: concrete repository implementations.
- `features/<feature>/application/`: use-cases and Riverpod providers.
- `features/<feature>/presentation/`: widgets and screens.

## Dependency direction

Presentation -> Application -> Domain contracts <- Data implementations.

The composition of concrete implementations is performed in Riverpod providers. Feature code must not access a global database singleton.

## Database lifecycle

`AppDatabase` is created by `appDatabaseProvider`. It lazily opens one SQLite connection per ProviderContainer and closes it when the provider container is disposed. Schema changes must be forward-only and must preserve user data.

## Logging and errors

Use `AppLogger` instead of direct `print` calls. Data-layer failures are logged with the original error and stack trace, then surfaced as an `AppException` subtype with a user-safe message. UI layers should not expose raw stack traces.

## Current limitations

- The catalogue still uses demo data until a parser adapter is audited and integrated.
- The library schema currently stores saved manga metadata only; it is not the complete Manga Appdatabase schema.
- Theme preferences are currently in-memory and will be persisted in a later implementation step.
- This architecture is a Flutter migration foundation, not a completed port of Kotatsu-Redo functionality.

## Provider registration

- `appLoggerProvider` supplies the logging abstraction.
- `appDatabaseProvider` owns the database object and its lifecycle.
- `libraryRepositoryProvider` binds the library domain contract to the SQLite implementation.
- `libraryServiceProvider` exposes library use-cases to presentation/application consumers.
- `mangaRepositoryProvider` currently binds to demo data; it is intentionally replaceable.
- `mangaCatalogueServiceProvider` exposes catalogue use-cases.
- `appStartupServiceProvider` coordinates initial database startup.

## Build verification on the development machine

Run from the project root:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

The archive was assembled from the supplied project and its source/configuration was reviewed. Flutter commands must be run on a machine with the Flutter SDK and Android toolchain installed.
