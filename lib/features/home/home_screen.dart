import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../catalogue/application/manga_providers.dart';
import '../catalogue/presentation/manga_card.dart';
import '../library/application/library_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueProvider);
    final savedCount = ref.watch(libraryEntriesProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Kotatsu')),
      body: catalogue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load home: $error')),
        data: (items) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Welcome to Kotatsu', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('$savedCount titles in your library'),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Popular titles', style: Theme.of(context).textTheme.titleLarge),
                TextButton(onPressed: () => context.go('/discover'), child: const Text('Explore')),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 226,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) => SizedBox(
                  width: 124,
                  child: MangaCard(
                    manga: items[index],
                    onTap: () => context.push('/manga/${items[index].id}'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Card(
              child: ListTile(
                leading: Icon(Icons.sync),
                title: Text('Manga sources'),
                subtitle: Text('Live sources and parser integration are the next technical milestone.'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.menu_book_outlined),
                title: Text('Reader'),
                subtitle: Text('Reader engine and chapter downloads are not implemented yet.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
