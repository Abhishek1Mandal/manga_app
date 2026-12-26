import 'package:flutter_test/flutter_test.dart';
import 'package:kotatsu_flutter/features/sources/domain/parser_contracts.dart';

void main() {
  group('MangaSource', () {
    test('maps real parser source metadata', () {
      final source = MangaSource.fromMap({
        'id': 'MANGADEX',
        'name': 'MangaDex',
        'language': 'en',
        'contentType': 'manga',
        'isBroken': false,
        'isEnabled': true,
      });

      expect(source.id, 'MANGADEX');
      expect(source.name, 'MangaDex');
      expect(source.language, 'en');
      expect(source.contentType, SourceContentType.manga);
      expect(source.isEnabled, isTrue);
      expect(source.isBroken, isFalse);
    });

    test('marks broken sources as disabled', () {
      final source = MangaSource.fromMap({
        'id': 'BROKEN',
        'name': 'Broken Source',
        'isBroken': true,
      });

      expect(source.isBroken, isTrue);
      expect(source.isEnabled, isFalse);
    });
  });

  test('maps manga search result', () {
    final manga = ParserMangaItem.fromMap({
      'id': '123',
      'sourceId': 'MANGADEX',
      'title': 'Example Manga',
      'coverUrl': 'https://example.com/cover.jpg',
      'authors': ['Author'],
      'tags': ['Action'],
      'rating': 0.82,
      'chapterCount': 12,
    });

    expect(manga.id, '123');
    expect(manga.sourceId, 'MANGADEX');
    expect(manga.title, 'Example Manga');
    expect(manga.authors, ['Author']);
    expect(manga.chapterCount, 12);
    expect(manga.rating, 0.82);
  });
}
