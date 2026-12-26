import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalogue/application/manga_providers.dart';
import '../library/application/library_providers.dart';
import '../library/domain/library_entry.dart';

class MangaDetailsScreen extends ConsumerWidget {
  const MangaDetailsScreen({super.key, required this.mangaId});

  final String mangaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mangaAsync = ref.watch(mangaByIdProvider(mangaId));
    final savedEntries = ref.watch(libraryEntriesProvider);
    final savedIds = savedEntries.valueOrNull?.map((entry) => entry.mangaId).toSet() ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Manga details')),
      body: mangaAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load manga: $error')),
        data: (manga) {
          if (manga == null) return const Center(child: Text('Manga not found.'));
          final saved = savedIds.contains(manga.id);
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: manga.coverUrl ?? '',
                      width: 124,
                      height: 178,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const SizedBox(
                        width: 124,
                        height: 178,
                        child: ColoredBox(color: Color(0xFFE5E5E5), child: Icon(Icons.menu_book, size: 42)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(manga.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('By ${manga.author}'),
                        const SizedBox(height: 8),
                        Text('★ ${manga.rating.toStringAsFixed(1)}  •  ${manga.status}'),
                        const SizedBox(height: 8),
                        Text('${manga.chapterCount} chapters'),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            final repository = ref.read(libraryRepositoryProvider);
                            if (saved) {
                              await repository.remove(manga.id);
                            } else {
                              await repository.save(LibraryEntry(mangaId: manga.id, title: manga.title, author: manga.author, coverUrl: manga.coverUrl, sourceId: manga.sourceId, savedAt: DateTime.now()));
                            }
                            ref.invalidate(libraryEntriesProvider);
                          },
                          icon: Icon(saved ? Icons.bookmark_remove : Icons.bookmark_add),
                          label: Text(saved ? 'Remove from library' : 'Add to library'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Synopsis', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(manga.description ?? ''),
              const SizedBox(height: 18),
              Text('Genres', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: manga.genres.map((genre) => Chip(label: Text(genre))).toList(),
              ),
              const SizedBox(height: 18),
              Text('Chapters', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(manga.latestChapter),
                  subtitle: const Text('Chapter metadata is sample data in this phase.'),
                  trailing: const Icon(Icons.lock_outline),
                  enabled: false,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Reader and live chapter loading will be connected after the original parser integration is verified.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          );
        },
      ),
    );
  }
}
