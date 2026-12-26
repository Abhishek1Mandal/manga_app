# Real Kotatsu Parser Engine Integration

## What is now integrated

Manga App uses the actual Kotatsu-Redo Kotlin/JVM parser library on Android.

- Gradle dependency pinned to `com.github.clquwu:kotatsu-parsers-redo:5f2e793e97`.
- Runtime registry reads `ParsersBundleImpl.sources`; source names are not hardcoded in Dart.
- `MangaLoaderContext` host implementation supplies OkHttp, an in-memory cookie jar, WebView JavaScript execution, WebView request capture, default source configuration and Android bitmap transformations.
- Flutter MethodChannel: `app.kotatsu/parser`.
- Operations: capabilities, source registry, per-source manga search, manga details, chapters, chapter page URLs and parser-aware image loading.
- Flutter screens: Manga Sources, source search, manga details and a basic chapter image reader.

## Where the sources come from

The original Kotatsu-Redo README describes 900+ online sources supplied by the separate `kotatsu-parsers-redo` library. The parser project is a Kotlin/JVM and Android library, and its documented usage is to provide a `MangaLoaderContext` and create a parser from a source.

The source list displayed in Manga App is read at runtime from the library registry. The app does not create fake source entries or hardcode a claimed source count.

## Current implementation boundaries

1. Android is the supported runtime for this parser library. iOS does not load this Kotlin/JVM engine.
2. This integration uses the parser library version pinned by the supplied Kotatsu-Redo source archive. It uses the parsers packaged in that dependency.
3. Automatic signed parser-bundle downloading/updating is not enabled yet. That is a separate security-sensitive step.
4. The current search flow is per source. Searching every source concurrently is not enabled; doing so without limits can trigger hundreds of simultaneous requests and rate limits.
5. The current source config adapter returns each parser's declared default value. A persisted per-source configuration UI is still required.
6. WebView request capture records URL, method and headers. Android's `WebResourceRequest` does not expose request bodies, so captured POST bodies are null.
7. Browser-interactive captcha/authorization flows are not yet implemented. Some sources may therefore fail even though their parser is present.
8. The chapter reader currently renders image pages. Text chapters returned as `data:text/html` need the dedicated HTML reader implementation.

## Parser bundle updates — security requirement

Kotatsu's parser bundle mechanism downloads executable DEX code. The upstream documentation explains that the bundle must be authenticated with a trusted signing key and that a fork must use its own signing key and publication location, or take no upstream bundles. The public key alone is not sufficient to publish updates; the private signing key must be kept secret.

Do not download arbitrary DEX files, disable signature checks, or reuse an unverified bundle URL. A future Manga App update service must:
- create a Manga App-owned signing key;
- keep the private key outside the source repository;
- publish signed manifests and bundles from a controlled release location;
- verify signature, API version, file size and SHA-256 hashes before loading;
- roll back to the built-in parser registry if an update fails.

## Build

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

If Gradle cannot resolve the parser artifact, check that JitPack is reachable and that the pinned revision is still available.

## License

Kotatsu-Redo and the parser library are GPL-3.0. Keep their copyright and license notices. Review corresponding-source obligations before distributing a build containing the parser library.
