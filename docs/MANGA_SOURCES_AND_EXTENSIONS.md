# Manga App — Manga Sources / Extensions

## What is included in this change

- Platform-neutral `MangaSource`, search request and parser capability DTOs.
- Riverpod providers for parser capabilities and source catalogue.
- Flutter `MethodChannel` adapter (`app.kotatsu/parser`).
- Manga Sources screen, searchable and filterable once the native parser returns sources.
- Discover screen shortcut to the source manager.
- Android capability bridge that clearly reports the parser runtime as not yet integrated.

## Where the 900+ sources come from

The supplied Kotatsu-Redo application source does not contain the parser implementation. It declares an external dependency:

`com.github.clquwu:kotatsu-parsers-redo`

The original app also downloads separately published, signed parser bundles from:

`https://github.com/Kotatsu-Redo/kotatsu-parsers-redo/releases/download/parsers-bundle`

The parser library is Kotlin/JVM and Android oriented. The original app provides a substantial `MangaLoaderContext` implementation and parser bundle verification/loading. Those pieces are not interchangeable with a simple Flutter HTTP request.

## Why this ZIP does not claim that 900+ sources are live

This update creates the Flutter-side extension/catalogue boundary and source-management UI. It does not yet embed or load the parser library. The Android bridge intentionally reports `parserIntegrated: false` until the runtime, context, source registry and signed bundle update path are implemented and tested.

Do not insert fabricated source names or claim a source count until the parser runtime returns its real registry.

## Next Android integration work

1. Pin and audit the exact `kotatsu-parsers-redo` revision and its GPL-3.0 obligations.
2. Add JitPack repository and the exact parser dependency to the Android app.
3. Implement a MangaLoaderContext using the app's OkHttp client, cookie jar, locale, JavaScript/WebView execution and image bitmap support.
4. Expose the built-in `ParsersBundleImpl` registry first.
5. Port the signed manifest, signature verification, hash verification and safe parser-bundle activation/update mechanism.
6. Implement `getSources`, `search`, `getMangaDetails`, `getChapters` and `getPageUrls` using serializable DTOs.
7. Add device tests against real sources and verify source failure handling.

## iOS support

The parser library identified by the original project is Kotlin/JVM and Android oriented. The Android MethodChannel adapter cannot run on iOS. iOS requires a separately audited Kotlin Multiplatform parser runtime, a Dart parser implementation, or another legally and technically suitable source adapter. Until then, iOS should report parser support as unavailable rather than show fake results.

## License

Kotatsu-Redo and its parser ecosystem are GPL-3.0 licensed. Review the parser repository's current LICENSE and preserve all required notices and corresponding-source obligations before redistributing a build that includes it.
