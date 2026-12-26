import 'library_entry.dart';

abstract interface class LibraryRepository {
  Future<List<LibraryEntry>> getAll();
  Future<void> save(LibraryEntry entry);
  Future<void> remove(String mangaId);
  Future<bool> contains(String mangaId);
}
