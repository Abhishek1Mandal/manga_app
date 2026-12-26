/// Platform-neutral boundary between the app and a manga source parser.
/// The concrete Manga Appparser adapter is intentionally not implemented until
/// its source, license, runtime requirements and iOS portability are audited.
class MangaSource {
  const MangaSource({required this.id, required this.name, this.language, this.isEnabled = true});
  final String id;
  final String name;
  final String? language;
  final bool isEnabled;
}

class SourceSearchRequest {
  const SourceSearchRequest({required this.query, this.page = 1, this.genres = const []});
  final String query;
  final int page;
  final List<String> genres;
}

abstract interface class MangaParser {
  Future<List<MangaSource>> getSources();
  Future<List<Object>> search(SourceSearchRequest request, {String? sourceId});
  Future<Object?> getMangaDetails(String sourceId, String mangaId);
  Future<List<Object>> getChapters(String sourceId, String mangaId);
  Future<List<String>> getPageUrls(String sourceId, String chapterId);
}
