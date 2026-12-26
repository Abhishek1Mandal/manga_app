# Phase 1 completion notes

## Included in this continuation
- Consolidated routing into `lib/core/navigation/app_router.dart`; branch navigation uses `StatefulShellRoute.indexedStack` so tab state is retained.
- Added SQLite database bootstrap (`lib/core/database/app_database.dart`) with versioned schema.
- Added persistent library repository and wired manga details save/remove actions to it.
- Added platform-neutral parser contracts. These are interfaces only; they do not claim that the external Manga Appparser is integrated.
- Removed duplicate legacy screen/router/theme files to avoid two competing implementations.

## Still outside Phase 1
- Real parser runtime / 900+ source catalogue.
- Live source search, chapter loading and reader page loading.
- Reading engine, downloads, backup/sync, trackers, community features, widgets and background update jobs.
- iOS-specific validation of parser/runtime dependencies.

## Build
Run `flutter pub get`, `flutter analyze`, `flutter test`, then `flutter run` from this directory. `sqflite` uses the platform SQLite implementation; Android and iOS are supported. Web is not a target for this database layer.
