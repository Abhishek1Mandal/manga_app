/// Platform-independent manga metadata contract.
/// Concrete parser and persistence implementations are introduced in later phases.
class Manga {
  const Manga({
    required this.id,
    required this.title,
    this.author,
    this.coverUrl,
    this.description,
    this.sourceId,
    this.genres = const [],
    this.status,
    this.rating = 0,
    this.latestChapter = '',
    this.chapterCount = 0,
  });

  final String id;
  final String title;
  final String? author;
  final String? coverUrl;
  final String? description;
  final String? sourceId;
  final List<String> genres;
  final String? status;
  final double rating;
  final String latestChapter;
  final int chapterCount;
}
