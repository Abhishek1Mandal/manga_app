import '../domain/library_entry.dart';
import '../domain/library_repository.dart';

/// Application use-cases for library operations. UI widgets call this service
/// rather than coordinating persistence details themselves.
final class LibraryService {
  const LibraryService(this._repository);
  final LibraryRepository _repository;

  Future<List<LibraryEntry>> getEntries() => _repository.getAll();
  Future<void> add(LibraryEntry entry) => _repository.save(entry);
  Future<void> remove(String mangaId) => _repository.remove(mangaId);
  Future<bool> contains(String mangaId) => _repository.contains(mangaId);
}
