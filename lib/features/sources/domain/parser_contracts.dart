/// Platform-neutral source and parser contracts.
///
/// Parser implementations must stay behind [MangaParser]. Native parser
/// objects must never cross the Flutter platform channel; only JSON DTOs do.
enum SourceContentType { manga, manhwa, manhua, comic, webtoon, unknown }

class MangaSource {
  const MangaSource({
    required this.id,
    required this.name,
    this.baseUrl,
    this.language,
    this.contentType = SourceContentType.unknown,
    this.isNsfw = false,
    this.isEnabled = true,
    this.isPinned = false,
    this.isWorking = true,
  });

  final String id;
  final String name;
  final String? baseUrl;
  final String? language;
  final SourceContentType contentType;
  final bool isNsfw;
  final bool isEnabled;
  final bool isPinned;
  final bool isWorking;

  factory MangaSource.fromMap(Map<Object?, Object?> map) {
    final typeName = (map['contentType'] as String?) ?? 'unknown';
    return MangaSource(
      id: (map['id'] ?? map['name'] ?? '').toString(),
      name: (map['name'] ?? map['id'] ?? 'Unknown source').toString(),
      baseUrl: map['baseUrl'] as String?,
      language: map['language'] as String?,
      contentType: SourceContentType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => SourceContentType.unknown,
      ),
      isNsfw: map['isNsfw'] == true,
      isEnabled: map['isEnabled'] != false,
      isPinned: map['isPinned'] == true,
      isWorking: map['isWorking'] != false,
    );
  }

  MangaSource copyWith({bool? isEnabled, bool? isPinned}) => MangaSource(
    id: id,
    name: name,
    baseUrl: baseUrl,
    language: language,
    contentType: contentType,
    isNsfw: isNsfw,
    isEnabled: isEnabled ?? this.isEnabled,
    isPinned: isPinned ?? this.isPinned,
    isWorking: isWorking,
  );
}

class SourceSearchRequest {
  const SourceSearchRequest({
    required this.query,
    this.page = 1,
    this.genres = const [],
    this.sourceIds,
  });

  final String query;
  final int page;
  final List<String> genres;
  final List<String>? sourceIds;

  Map<String, Object?> toMap() => {
    'query': query,
    'page': page,
    'genres': genres,
    if (sourceIds != null) 'sourceIds': sourceIds,
  };
}

class ParserCapabilities {
  const ParserCapabilities({
    required this.platform,
    required this.integrated,
    this.sourceCount = 0,
    this.supportedOperations = const [],
    this.message,
  });

  final String platform;
  final bool integrated;
  final int sourceCount;
  final List<String> supportedOperations;
  final String? message;

  factory ParserCapabilities.fromMap(Map<Object?, Object?> map) => ParserCapabilities(
    platform: (map['platform'] ?? 'unknown').toString(),
    integrated: map['parserIntegrated'] == true,
    sourceCount: (map['sourceCount'] as num?)?.toInt() ?? 0,
    supportedOperations: (map['supportedOperations'] as List? ?? const []).map((e) => e.toString()).toList(),
    message: map['message'] as String?,
  );
}

abstract interface class MangaParser {
  Future<ParserCapabilities> getCapabilities();
  Future<List<MangaSource>> getSources();
  Future<List<Map<String, Object?>>> search(SourceSearchRequest request);
  Future<Map<String, Object?>?> getMangaDetails(String sourceId, String mangaId);
  Future<List<Map<String, Object?>>> getChapters(String sourceId, String mangaId);
  Future<List<String>> getPageUrls(String sourceId, String chapterId);
}
