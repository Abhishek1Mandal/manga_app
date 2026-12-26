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
