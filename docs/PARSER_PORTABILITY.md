# Parser portability investigation

## Why this is the main migration risk

The Android app depends on `com.github.clquwu:kotatsu-parsers-redo`; the parser implementation is external to the uploaded application source archive. The Android app's parser bundle URL also points to a separate parsers-bundle release. The archive alone does not establish that parser code is portable to iOS.

## Required next source

Obtain the exact `kotatsu-parsers-redo` source revision matching the version catalog entry and the parser-bundle repository/source. Review:
- license and redistribution rights
- Kotlin/JVM and Android dependencies
- reflection, scripting, dynamic class loading and bytecode assumptions
- HTTP stack, cookies, TLS and WebView dependencies
- source metadata and parser bundle signature/update format
- whether Kotlin Multiplatform targets are available

## Candidate architectures

### A. Android native bridge + iOS Dart implementation
Best near-term path if parser library is Android/JVM-only. Android retains the parser engine; iOS requires a Dart implementation or approved remote parser service. Keep all app-facing models in Dart DTOs.

### B. Kotlin Multiplatform parser core
Preferred if the parser project can be made genuinely multiplatform and its dependencies support iOS. Expose the shared Kotlin API to Android and iOS through platform adapters. This is not proven by the uploaded app archive.

### C. Dart parser engine
Most portable long-term option, but requires source-by-source migration and extensive regression tests. Avoid claiming all sources are supported until tested against live source fixtures.

## Required Dart contract

`ParserCatalog`, `MangaSource`, `SourceCapabilities`, `MangaSearchRequest`, `MangaSummary`, `MangaDetails`, `Chapter`, `Page`, `SourceAuthentication` and `ParserError` should be platform-neutral domain types. Platform adapters translate these DTOs to/from native or Dart parser implementations.
