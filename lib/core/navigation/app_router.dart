import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/discover/presentation/discover_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/manga_details/manga_details_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/sources/presentation/sources_screen.dart';
import '../../features/sources/presentation/parser_browse_screens.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => KotatsuShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/discover', builder: (_, __) => const DiscoverScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/library', builder: (_, __) => const LibraryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen())]),
        ],
      ),
      GoRoute(path: '/manga/:id', builder: (_, state) => MangaDetailsScreen(mangaId: state.pathParameters['id']!)),
      GoRoute(path: '/sources', builder: (_, __) => const SourcesScreen()),
      GoRoute(path: '/sources/:sourceId', builder: (_, state) => SourceSearchScreen(sourceId: state.pathParameters['sourceId']!)),
      GoRoute(path: '/sources/:sourceId/manga/:mangaId', builder: (_, state) => ParserMangaDetailsScreen(sourceId: state.pathParameters['sourceId']!, mangaId: state.pathParameters['mangaId']!)),
      GoRoute(path: '/sources/:sourceId/manga/:mangaId/chapter/:chapterId', builder: (_, state) => ParserChapterReaderScreen(sourceId: state.pathParameters['sourceId']!, chapterId: state.pathParameters['chapterId']!)),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class KotatsuShell extends StatelessWidget {
  const KotatsuShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
        NavigationDestination(icon: Icon(Icons.bookmarks_outlined), selectedIcon: Icon(Icons.bookmarks), label: 'Library'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
      ],
    ),
  );
}
