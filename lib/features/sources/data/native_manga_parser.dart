import 'package:flutter/services.dart';

import '../domain/parser_contracts.dart';

/// Calls the real Kotatsu Kotlin/JVM parser runtime on Android.
/// iOS intentionally reports the parser as unavailable until a portable
/// parser runtime is selected and implemented.
class NativeMangaParser implements MangaParser {
  NativeMangaParser({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('app.kotatsu/parser');

  final MethodChannel _channel;

  @override
  Future<ParserCapabilities> getCapabilities() async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>('capabilities');
      return ParserCapabilities.fromMap(result ?? const {});
    } on MissingPluginException {
      return const ParserCapabilities(
        platform: 'unsupported',
        integrated: false,
        message: 'The Kotatsu parser runtime is currently available on Android only.',
      );
    } on PlatformException catch (error) {
      return ParserCapabilities(
        platform: 'android',
        integrated: false,
        message: error.message ?? error.code,
      );
    }
  }

  @override
  Future<List<MangaSource>> getSources() async {
    final result = await _channel.invokeListMethod<Object?>('getSources');
    return (result ?? const [])
        .whereType<Map>()
        .map((item) => MangaSource.fromMap(item.cast<Object?, Object?>()))
        .toList(growable: false);
  }

  @override
  Future<List<ParserMangaItem>> search(SourceSearchRequest request) async {
    final result = await _channel.invokeListMethod<Object?>('search', request.toMap());
    return (result ?? const [])
        .whereType<Map>()
        .map((item) => ParserMangaItem.fromMap(item.cast<Object?, Object?>()))
        .toList(growable: false);
  }

  @override
  Future<ParserMangaItem?> getMangaDetails(String sourceId, String mangaId) async {
    final result = await _channel.invokeMapMethod<Object?, Object?>(
      'getMangaDetails',
      {'sourceId': sourceId, 'mangaId': mangaId},
    );
    return result == null ? null : ParserMangaItem.fromMap(result);
  }

  @override
  Future<List<ParserChapter>> getChapters(String sourceId, String mangaId) async {
    final result = await _channel.invokeListMethod<Object?>(
      'getChapters',
      {'sourceId': sourceId, 'mangaId': mangaId},
    );
    return (result ?? const [])
        .whereType<Map>()
        .map((item) => ParserChapter.fromMap(item.cast<Object?, Object?>()))
        .toList(growable: false);
  }

  @override
  Future<List<String>> getPageUrls(String sourceId, String chapterId) async {
    final result = await _channel.invokeListMethod<Object?>(
      'getPageUrls',
      {'sourceId': sourceId, 'chapterId': chapterId},
    );
    return (result ?? const []).map((value) => value.toString()).toList(growable: false);
  }
  @override
  Future<Uint8List> loadImage(String sourceId, String url) async {
    final bytes = await _channel.invokeMethod<Uint8List>(
      'loadImage',
      {'sourceId': sourceId, 'url': url},
    );
    if (bytes == null || bytes.isEmpty) {
      throw StateError('The parser returned an empty image response.');
    }
    return bytes;
  }

}
