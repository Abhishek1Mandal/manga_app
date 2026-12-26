import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../logging/app_logger.dart';
import '../services/app_startup_service.dart';

final appLoggerProvider = Provider<AppLogger>((ref) => const DeveloperAppLogger());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(logger: ref.watch(appLoggerProvider));
  ref.onDispose(() => database.close());
  return database;
});

final appStartupServiceProvider = Provider<AppStartupService>((ref) {
  return AppStartupService(
    database: ref.watch(appDatabaseProvider),
    logger: ref.watch(appLoggerProvider),
  );
});
