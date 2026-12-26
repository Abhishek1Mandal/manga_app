import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/library_entry.dart';
import '../domain/library_repository.dart';

final class SqliteLibraryRepository implements LibraryRepository {
  const SqliteLibraryRepository({required AppDatabase database, required AppLogger logger})
      : _database = database,
        _logger = logger;

  final AppDatabase _database;
  final AppLogger _logger;

  @override
  Future<List<LibraryEntry>> getAll() async {
    try {
      final db = await _database.database;
      final rows = await db.query('library_manga', orderBy: 'saved_at DESC');
      return rows.map(LibraryEntry.fromMap).toList(growable: false);
    } catch (error, stackTrace) {
      _logger.error('Could not read library entries.', name: 'LibraryRepository', error: error, stackTrace: stackTrace);
      throw RepositoryException('Could not load your library.', cause: error, stackTrace: stackTrace);
    }
  }

  @override
  Future<void> save(LibraryEntry entry) async {
    try {
      final db = await _database.database;
      await db.insert('library_manga', entry.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (error, stackTrace) {
      _logger.error('Could not save manga ${entry.mangaId}.', name: 'LibraryRepository', error: error, stackTrace: stackTrace);
      throw RepositoryException('Could not save this manga to your library.', cause: error, stackTrace: stackTrace);
    }
  }

  @override
  Future<void> remove(String mangaId) async {
    try {
      final db = await _database.database;
      await db.delete('library_manga', where: 'manga_id = ?', whereArgs: [mangaId]);
    } catch (error, stackTrace) {
      _logger.error('Could not remove manga $mangaId.', name: 'LibraryRepository', error: error, stackTrace: stackTrace);
      throw RepositoryException('Could not remove this manga from your library.', cause: error, stackTrace: stackTrace);
    }
  }

  @override
  Future<bool> contains(String mangaId) async {
    try {
      final db = await _database.database;
      final rows = await db.query('library_manga', columns: ['manga_id'], where: 'manga_id = ?', whereArgs: [mangaId], limit: 1);
      return rows.isNotEmpty;
    } catch (error, stackTrace) {
      _logger.error('Could not check library membership for $mangaId.', name: 'LibraryRepository', error: error, stackTrace: stackTrace);
      throw RepositoryException('Could not check whether this manga is in your library.', cause: error, stackTrace: stackTrace);
    }
  }
}
