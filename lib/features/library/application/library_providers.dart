import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/app_dependencies.dart';
import '../data/sqlite_library_repository.dart';
import '../domain/library_entry.dart';
import '../domain/library_repository.dart';
import 'library_service.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return SqliteLibraryRepository(
    database: ref.watch(appDatabaseProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

final libraryServiceProvider = Provider<LibraryService>((ref) {
  return LibraryService(ref.watch(libraryRepositoryProvider));
});

final libraryEntriesProvider = FutureProvider<List<LibraryEntry>>((ref) {
  return ref.watch(libraryServiceProvider).getEntries();
});
