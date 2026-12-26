import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' hide DatabaseException;

import '../errors/app_exception.dart';
import '../logging/app_logger.dart';

/// Owns the SQLite connection. Create it through [appDatabaseProvider]; do not
/// access a global singleton from feature code.
final class AppDatabase {
  AppDatabase({required AppLogger logger}) : _logger = logger;

  static const databaseName = 'kotatsu_flutter.db';
  static const schemaVersion = 1;

  final AppLogger _logger;
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    final current = _database;
    if (current != null && current.isOpen) return current;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    try {
      final directory = await getDatabasesPath();
      final db = await openDatabase(
        p.join(directory, databaseName),
        version: schemaVersion,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      );
      _database = db;
      _logger.info('Database opened (schema $schemaVersion).', name: 'Database');
      return db;
    } catch (error, stackTrace) {
      _opening = null;
      _logger.error('Failed to open local database.', name: 'Database', error: error, stackTrace: stackTrace);
      throw DatabaseException('Unable to open the local database.', cause: error, stackTrace: stackTrace);
    }
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE library_manga (
        manga_id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        author TEXT,
        cover_url TEXT,
        source_id TEXT,
        saved_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE app_settings (
        setting_key TEXT PRIMARY KEY NOT NULL,
        setting_value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    // Add one forward-only migration per schema version here. Never delete
    // user data during an upgrade. Example: if (oldVersion < 2) { ... }
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    _opening = null;
    if (db != null && db.isOpen) await db.close();
  }
}
