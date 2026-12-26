# Manga App Migration — Phase 2

## Included in this ZIP

This phase adds a functional catalogue/discovery UI foundation using temporary demo manga records:

- Manga domain model and repository interface.
- Demo repository (not connected to the original Manga Appparser).
- Riverpod providers for catalogue, manga detail lookup and saved manga IDs.
- Discover screen with title/author search.
- Genre filter and sorting by popularity/default, rating and title.
- Manga cards with cover loading and error fallback.
- Manga detail screen with synopsis, genres, metadata and save/remove action.
- Library screen showing saved titles.
- Home screen with popular demo titles and navigation.
- GoRouter route for manga details.

## Important limitations

This is an incremental implementation, not a complete Manga Appconversion.

- Catalogue entries and chapter metadata are sample data.
- Manga source discovery, live parsing and source authentication are not implemented.
- Saved manga state is in memory only and resets when the app restarts.
- Database/Room migration is not implemented.
- Chapter fetching and the reader are not implemented.
- Downloads, offline reading, update checks and notifications are not implemented.
- iOS compatibility has not been validated on an iOS device.

The repository interface is deliberately separated from the demo implementation so it can later be connected to a verified parser/data source without coupling UI screens to parser-specific APIs.

## Apply this ZIP

1. Back up your current `kotatsu_flutter` folder.
2. Extract this ZIP.
3. Copy/merge the `kotatsu/` folder contents into your existing project folder, replacing files when prompted.
4. Keep your existing local Android SDK configuration if it differs from the included project configuration.
5. Run:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter run
```

If you want to preserve the exact Gradle files that already build on your machine, do not overwrite `android/build.gradle.kts` or `android/app/build.gradle.kts` with files from this archive; keep your working local versions.

## Next milestone

Verify the original Manga Appparser dependency source, revision, license and platform support. Then implement the real parser adapter and replace `DemoMangaRepository`.
