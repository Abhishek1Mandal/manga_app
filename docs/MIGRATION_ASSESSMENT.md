# Kotatsu-Redo → Flutter migration assessment

## Source inspected

- Archive: `Kotatsu-Redo-devel.zip`
- Android application version in `app/build.gradle`: `9.9.2` (versionCode `2054`)
- Android application ID: `io.github.kotatsuredo.kotatsu`
- Android namespace: `org.koitharu.kotatsu`
- Android minimum SDK: 23
- Kotlin source files under `app/src/main/kotlin`: 1,360
- The archive contains an Android Gradle application (`:app`), not an existing Flutter project.

## Architecture findings

The Android app is a substantial native application. Its Gradle configuration includes:
- Manga Appparser dependency: `com.github.clquwu:kotatsu-parsers-redo`
- Jetpack Compose and Android Views
- Room database and KSP-generated code
- Hilt dependency injection
- WorkManager
- OkHttp / Okio / Kotlin serialization
- Coil image stack and specialized image decoders
- Android-specific services and platform integrations
- ONNX Runtime and other native Android libraries

A direct Kotlin-to-Dart syntax conversion would not preserve behavior. The app needs a domain-level migration: retain behavior and data contracts while replacing Android UI, persistence, lifecycle, scheduling, file access and platform integrations.

## Parser decision: hybrid compatibility boundary, with a portability gate

The parser library is currently a JVM/Android dependency. The source archive does not include its implementation. It is therefore not safe to claim that it can run on iOS.

Recommended investigation:
1. Android: prototype a Flutter MethodChannel/Pigeon boundary around the existing parser library. Keep parser execution on Android and expose typed source/search/details/chapter/page operations to Dart.
2. iOS: evaluate whether the parser project can be compiled for Kotlin Multiplatform/iOS. If not, create a Dart parser contract and port parser implementations or move parsing to a separately hosted service only if the product's privacy, availability and source-site constraints permit it.
3. Keep the UI and domain models platform-neutral. Do not expose Kotlin parser classes directly to Dart.
4. Build a capability matrix per source: search, browse, details, chapters, page list, image headers, authentication, cookies, anti-bot behavior and source-specific settings.

This is a decision framework, not a completed parser integration. The parser repository/source code and its license/build configuration must be reviewed before selecting a final implementation.

## Flutter foundation created

- Flutter app entry point
- Riverpod dependency injection foundation
- GoRouter shell with Home, Discover, Library and Settings tabs
- Material 3 light/dark theme
- Initial package manifest
- Migration documentation

The placeholder screens are intentionally labelled as not connected. They are not feature-complete replacements.

## Work still required for full parity

- Inventory every Kotlin feature, repository, Room entity/DAO/migration and background worker.
- Extract and document domain models and business rules.
- Port Room schema and migration semantics to Drift/SQLite, including backup compatibility.
- Implement parser bridge and iOS parser strategy.
- Port library, browse/search, manga details, reader modes, downloads, history, categories, bookmarks, tracking, backup/restore, sync, recommendations, statistics and settings.
- Replace Android WorkManager, notifications, storage access, share intents, billing and lifecycle integrations with cross-platform implementations and platform-specific adapters.
- Add unit, integration, golden and device tests.
- Verify Android and iOS builds on actual toolchains.

## Current validation status

The current execution environment does not have the Flutter SDK installed. The scaffold has not been compiled or tested with `flutter analyze`, `flutter test`, Android Gradle or Xcode. Run these validations in an environment with Flutter and the platform toolchains installed.
