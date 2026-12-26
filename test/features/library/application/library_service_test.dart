import 'package:flutter_test/flutter_test.dart';
import 'package:kotatsu_flutter/features/library/application/library_service.dart';
import 'package:kotatsu_flutter/features/library/domain/library_entry.dart';
import 'package:kotatsu_flutter/features/library/domain/library_repository.dart';

class _FakeLibraryRepository implements LibraryRepository {
  final Map<String, LibraryEntry> _entries = {};

  @override
  Future<bool> contains(String mangaId) async => _entries.containsKey(mangaId);

  @override
  Future<List<LibraryEntry>> getAll() async => _entries.values.toList();

  @override
  Future<void> remove(String mangaId) async {
    _entries.remove(mangaId);
  }

  @override
  Future<void> save(LibraryEntry entry) async {
    _entries[entry.mangaId] = entry;
  }
}

void main() {
  test('library service delegates add, contains, list and remove use-cases', () async {
    final service = LibraryService(_FakeLibraryRepository());
    final entry = LibraryEntry(
      mangaId: 'manga-1',
      title: 'Test Manga',
      savedAt: DateTime.utc(2026, 1, 1),
    );

    await service.add(entry);
    expect(await service.contains('manga-1'), isTrue);
    expect((await service.getEntries()).single.title, 'Test Manga');

    await service.remove('manga-1');
    expect(await service.contains('manga-1'), isFalse);
  });
}
