# Manga App – Phase 1 Foundation

Cross-platform Flutter foundation for the Kotatsu-Redo migration. Phase 1 contains navigation, theme control, demo catalogue/detail UI, parser boundary contracts, and a persistent SQLite-backed local library.

## Requirements
- Flutter 3.27 or newer
- Dart 3.6 or newer
- Android SDK / Xcode as appropriate for the target platform

## Run
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Scope warning
This is not a completed Manga Appclone and does not include the external Manga Appparser implementation. Demo catalogue entries are sample data. Parser integration is gated on auditing the external parser source, license, dependencies and iOS portability.

See `PHASE_1_COMPLETION_NOTES.md` and `docs/` for migration details.\n\nSee `docs/REAL_KOTATSU_PARSER_INTEGRATION.md` for the Android parser runtime, platform limits, and bundle security requirements.\n

## Real Kotatsu parser runtime (Android)

The Android app now depends on the pinned Kotatsu-Redo parser library and loads its built-in source registry at runtime. Open **Discover → Manga Sources**, choose a source, search for a title, open its details, and select a chapter. Page images are fetched through the selected parser's OkHttp interceptor so source-specific headers and image transformations can be applied.

See `docs/REAL_KOTATSU_PARSER_INTEGRATION.md` for the parser version, host capabilities, known limitations, parser-bundle security requirements, and build instructions.

The parser is Kotlin/JVM and Android-oriented. The iOS app currently reports parser support as unavailable.
