import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/app_dependencies.dart';

import 'app/kotatsu_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  try {
    await container.read(appStartupServiceProvider).initialize();
  } catch (error, stackTrace) {
    container.read(appLoggerProvider).error(
      'Application startup could not initialize all services.',
      name: 'Startup',
      error: error,
      stackTrace: stackTrace,
    );
    // Continue to the UI. Screens that require the database will display their
    // normal error state instead of preventing the app from opening.
  }
  runApp(UncontrolledProviderScope(container: container, child: const KotatsuApp()));
}
