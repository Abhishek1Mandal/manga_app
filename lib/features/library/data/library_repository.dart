import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../domain/library_entry.dart';

class LibraryRepository {
  LibraryRepository(this._database);
  final AppDatabase _database;

  Future<List<LibraryEntry>> getAll() async {
    final db = await _database.database;
    final rows = await db.query('library_manga', orderBy: 'saved_at DESC');
    return rows.map(LibraryEntry.fromMap).toList(growable: false);
  }

  Future<void> save(LibraryEntry entry) async {
    final db = await _database.database;
    await db.insert('library_manga', entry.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> remove(String mangaId) async {
    final db = await _database.database;
    await db.delete('library_manga', where: 'manga_id = ?', whereArgs: [mangaId]);
  }

  Future<bool> contains(String mangaId) async {
    final db = await _database.database;
    final rows = await db.query('library_manga', columns: ['manga_id'], where: 'manga_id = ?', whereArgs: [mangaId], limit: 1);
    return rows.isNotEmpty;
  }
}
