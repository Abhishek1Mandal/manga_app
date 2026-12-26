import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/navigation/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';

class KotatsuApp extends ConsumerWidget {
  const KotatsuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final pureBlack = ref.watch(pureBlackThemeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Manga App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: pureBlack ? AppTheme.black : AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
