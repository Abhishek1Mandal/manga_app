import 'dart:typed_data';

/// Data-transfer models and the platform-neutral contract for Kotatsu parsers.
enum SourceContentType {
  manga, manhwa, manhua, hentai, comics, novel, oneShot, doujinshi, imageSet, artistCg, gameCg, other, book, unknown
}

class MangaSource {
  const MangaSource({
    required this.id,
    required this.name,
    this.language,
    this.contentType = SourceContentType.unknown,
    this.isBroken = false,
    this.isEnabled = true,
    this.isNsfw = false,
    this.isPinned = false,
  });

  final String id;
  final String name;
  final String? language;
  final SourceContentType contentType;
  final bool isBroken;
  final bool isEnabled;
  final bool isNsfw;
  final bool isPinned;

  factory MangaSource.fromMap(Map<Object?, Object?> map) {
    final rawType = (map['contentType'] ?? 'unknown').toString();
    final normalized = rawType
        .replaceAll('_', '')
        .replaceAll('-', '')
        .toLowerCase();
    final type = SourceContentType.values.firstWhere(
      (value) => value.name.toLowerCase() == normalized,
      orElse: () => SourceContentType.unknown,
    );
    return MangaSource(
      id: (map['id'] ?? map['name'] ?? '').toString(),
      name: (map['name'] ?? map['id'] ?? 'Unknown source').toString(),
      language: map['language']?.toString(),
      contentType: type,
      isBroken: map['isBroken'] == true,
      isEnabled: map['isEnabled'] != false && map['isBroken'] != true,
      isNsfw: map['isNsfw'] == true,
      isPinned: map['isPinned'] == true,
    );
  }
}

class ParserCapabilities {
  const ParserCapabilities({
    required this.platform,
    required this.integrated,
    this.sourceCount = 0,
    this.parserVersion,
    this.parserRevision,
    this.parserApiVersion,
    this.supportedOperations = const [],
    this.message,
  });

  final String platform;
  final bool integrated;
  final int sourceCount;
  final int? parserVersion;
  final String? parserRevision;
  final int? parserApiVersion;
  final List<String> supportedOperations;
  final String? message;

  factory ParserCapabilities.fromMap(Map<Object?, Object?> map) => ParserCapabilities(
    platform: (map['platform'] ?? 'unknown').toString(),
    integrated: map['parserIntegrated'] == true,
    sourceCount: (map['sourceCount'] as num?)?.toInt() ?? 0,
    parserVersion: (map['parserVersion'] as num?)?.toInt(),
    parserRevision: map['parserRevision']?.toString(),
    parserApiVersion: (map['parserApiVersion'] as num?)?.toInt(),
    supportedOperations: (map['supportedOperations'] as List? ?? const [])
        .map((value) => value.toString()).toList(growable: false),
    message: map['message']?.toString(),
  );
}

class SourceSearchRequest {
  const SourceSearchRequest({
    required this.query,
    required this.sourceId,
    this.page = 1,
    this.limit = 20,
  });

  final String query;
  final String sourceId;
  final int page;
  final int limit;

  Map<String, Object?> toMap() => {
    'query': query,
    'sourceId': sourceId,
    'page': page,
    'limit': limit,
  };
}

class ParserMangaItem {
  const ParserMangaItem({
    required this.id,
    required this.sourceId,
    required this.title,
    this.url,
    this.publicUrl,
    this.coverUrl,
    this.largeCoverUrl,
    this.description,
    this.authors = const [],
    this.tags = const [],
    this.rating = 0,
    this.status,
    this.chapterCount = 0,
  });

  final String id;
  final String sourceId;
  final String title;
  final String? url;
  final String? publicUrl;
  final String? coverUrl;
  final String? largeCoverUrl;
  final String? description;
  final List<String> authors;
  final List<String> tags;
  final double rating;
  final String? status;
  final int chapterCount;

  factory ParserMangaItem.fromMap(Map<Object?, Object?> map) => ParserMangaItem(
    id: (map['id'] ?? '').toString(),
    sourceId: (map['sourceId'] ?? '').toString(),
    title: (map['title'] ?? 'Untitled').toString(),
    url: map['url']?.toString(),
    publicUrl: map['publicUrl']?.toString(),
    coverUrl: map['coverUrl']?.toString(),
    largeCoverUrl: map['largeCoverUrl']?.toString(),
    description: map['description']?.toString(),
    authors: (map['authors'] as List? ?? const []).map((e) => e.toString()).toList(),
    tags: (map['tags'] as List? ?? const []).map((e) => e.toString()).toList(),
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    status: map['status']?.toString(),
    chapterCount: (map['chapterCount'] as num?)?.toInt() ?? 0,
  );
}

class ParserChapter {
  const ParserChapter({
    required this.id,
    required this.sourceId,
    this.title,
    this.number = 0,
    this.volume = 0,
    this.scanlator,
    this.uploadDate = 0,
    this.branch,
  });

  final String id;
  final String sourceId;
  final String? title;
  final double number;
  final int volume;
  final String? scanlator;
  final int uploadDate;
  final String? branch;

  String get displayTitle {
    if (title?.isNotEmpty == true) return title!;
    if (number > 0) return 'Chapter ${number == number.roundToDouble() ? number.toInt() : number}';
    return 'Chapter';
  }

  factory ParserChapter.fromMap(Map<Object?, Object?> map) => ParserChapter(
    id: (map['id'] ?? '').toString(),
    sourceId: (map['sourceId'] ?? '').toString(),
    title: map['title']?.toString(),
    number: (map['number'] as num?)?.toDouble() ?? 0,
    volume: (map['volume'] as num?)?.toInt() ?? 0,
    scanlator: map['scanlator']?.toString(),
    uploadDate: (map['uploadDate'] as num?)?.toInt() ?? 0,
    branch: map['branch']?.toString(),
  );
}

abstract interface class MangaParser {
  Future<ParserCapabilities> getCapabilities();
  Future<List<MangaSource>> getSources();
  Future<List<ParserMangaItem>> search(SourceSearchRequest request);
  Future<ParserMangaItem?> getMangaDetails(String sourceId, String mangaId);
  Future<List<ParserChapter>> getChapters(String sourceId, String mangaId);
  Future<List<String>> getPageUrls(String sourceId, String chapterId);
  Future<Uint8List> loadImage(String sourceId, String url);
}
