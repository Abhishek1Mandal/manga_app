import 'package:flutter_test/flutter_test.dart';
import 'package:kotatsu_flutter/features/sources/domain/parser_contracts.dart';

void main() {
  group('MangaSource', () {
    test('parses source metadata returned by native parser', () {
      final source = MangaSource.fromMap({
        'id': 'MANGADEX',
        'name': 'MangaDex',
        'language': 'en',
        'contentType': 'manga',
        'isNsfw': false,
        'isEnabled': true,
        'isPinned': true,
        'isWorking': true,
      });

      expect(source.id, 'MANGADEX');
      expect(source.name, 'MangaDex');
      expect(source.language, 'en');
      expect(source.contentType, SourceContentType.manga);
      expect(source.isPinned, isTrue);
      expect(source.isEnabled, isTrue);
    });

    test('uses safe defaults for incomplete metadata', () {
      final source = MangaSource.fromMap({'name': 'Example'});

      expect(source.id, 'Example');
      expect(source.isEnabled, isTrue);
      expect(source.isNsfw, isFalse);
      expect(source.contentType, SourceContentType.unknown);
    });
  });
}
