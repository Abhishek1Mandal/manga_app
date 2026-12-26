import '../database/app_database.dart';
import '../logging/app_logger.dart';

/// Coordinates startup tasks without putting initialization logic in widgets.
final class AppStartupService {
  const AppStartupService({required AppDatabase database, required AppLogger logger})
      : _database = database,
        _logger = logger;

  final AppDatabase _database;
  final AppLogger _logger;

  Future<void> initialize() async {
    _logger.info('Application startup started.', name: 'Startup');
    await _database.database;
    _logger.info('Application startup completed.', name: 'Startup');
  }
}
