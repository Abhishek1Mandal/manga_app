import 'package:flutter/services.dart';

import '../domain/parser_contracts.dart';

/// Flutter adapter for the Android parser runtime.
///
/// The Android implementation is responsible for loading Kotatsu parser
/// bundles and translating their models to primitive Map/List values.
/// iOS intentionally reports unsupported until a portable parser runtime
/// or Dart source implementation is available.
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
        message: 'No native parser adapter is registered on this platform.',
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
    final capabilities = await getCapabilities();
    if (!capabilities.integrated) return const [];
    final result = await _invokeList('getSources');
    return result.map((item) => MangaSource.fromMap(item)).toList(growable: false);
  }

  @override
  Future<List<Map<String, Object?>>> search(SourceSearchRequest request) async {
    final result = await _invokeList('search', request.toMap());
    return result.map((item) => item.cast<String, Object?>()).toList(growable: false);
  }

  @override
  Future<Map<String, Object?>?> getMangaDetails(String sourceId, String mangaId) async {
    final result = await _channel.invokeMapMethod<Object?, Object?>(
      'getMangaDetails',
      {'sourceId': sourceId, 'mangaId': mangaId},
    );
    return result?.cast<String, Object?>();
  }

  @override
  Future<List<Map<String, Object?>>> getChapters(String sourceId, String mangaId) async {
    final result = await _invokeList('getChapters', {'sourceId': sourceId, 'mangaId': mangaId});
    return result.map((item) => item.cast<String, Object?>()).toList(growable: false);
  }

  @override
  Future<List<String>> getPageUrls(String sourceId, String chapterId) async {
    final result = await _invokeList('getPageUrls', {'sourceId': sourceId, 'chapterId': chapterId});
    return result.map((item) => item['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList();
  }

  Future<List<Map<Object?, Object?>>> _invokeList(String method, [Map<String, Object?>? arguments]) async {
    final result = await _channel.invokeListMethod<Object?>(method, arguments);
    return (result ?? const [])
        .whereType<Map>()
        .map((item) => item.cast<Object?, Object?>())
        .toList(growable: false);
  }
}
