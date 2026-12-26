class LibraryEntry {
  const LibraryEntry({required this.mangaId, required this.title, this.author, this.coverUrl, this.sourceId, required this.savedAt});
  final String mangaId;
  final String title;
  final String? author;
  final String? coverUrl;
  final String? sourceId;
  final DateTime savedAt;

  Map<String, Object?> toMap() => {
    'manga_id': mangaId, 'title': title, 'author': author, 'cover_url': coverUrl,
    'source_id': sourceId, 'saved_at': savedAt.millisecondsSinceEpoch,
  };
  factory LibraryEntry.fromMap(Map<String, Object?> map) => LibraryEntry(
    mangaId: map['manga_id'] as String, title: map['title'] as String,
    author: map['author'] as String?, coverUrl: map['cover_url'] as String?,
    sourceId: map['source_id'] as String?,
    savedAt: DateTime.fromMillisecondsSinceEpoch(map['saved_at'] as int),
  );
}
