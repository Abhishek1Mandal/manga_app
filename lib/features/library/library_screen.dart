import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../catalogue/application/manga_providers.dart';
import '../catalogue/presentation/manga_card.dart';
import 'application/library_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIds = ref.watch(libraryEntriesProvider).valueOrNull?.map((entry) => entry.mangaId).toSet() ?? <String>{};
    final catalogue = ref.watch(catalogueProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: catalogue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load library: $error')),
        data: (items) {
          final saved = items.where((manga) => savedIds.contains(manga.id)).toList();
          if (saved.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.collections_bookmark_outlined, size: 54),
                    SizedBox(height: 12),
                    Text('Your library is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    SizedBox(height: 6),
                    Text('Save manga from Discover to see them here.', textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: saved.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: .57,
            ),
            itemBuilder: (context, index) {
              final manga = saved[index];
              return MangaCard(
                manga: manga,
                isSaved: true,
                onTap: () => context.push('/manga/${manga.id}'),
                onSave: () async {
                  await ref.read(libraryRepositoryProvider).remove(manga.id);
                  ref.invalidate(libraryEntriesProvider);
                },
              );
            },
          );
        },
      ),
    );
  }
}
