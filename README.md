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

See `PHASE_1_COMPLETION_NOTES.md` and `docs/` for migration details.


## Manga sources / extensions

The Flutter source catalogue screen and parser adapter contract are under
`lib/features/sources/`. Open **Discover → extension icon** to view parser
status and the source catalogue screen.

The current Android bridge intentionally reports that the parser runtime is
not integrated yet. The 900+ source implementations belong to the separate
Kotatsu-Redo Kotlin/JVM parser library and signed parser bundles; they are not
embedded in the Flutter project ZIP. See
`docs/MANGA_SOURCES_AND_EXTENSIONS.md` before enabling a real parser runtime.
