import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/library_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(libraryEntriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Could not load library: $error')),
        data: (items) => items.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.collections_bookmark_outlined, size: 58, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16), Text('Your library is empty', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8), const Text('Open a manga and add it to your library.', textAlign: TextAlign.center),
            ])))
          : ListView.separated(
              padding: const EdgeInsets.all(12), itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) { final item = items[index]; return Card(child: ListTile(
                leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: CachedNetworkImage(
                  imageUrl: item.coverUrl ?? '', width: 48, height: 64, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const SizedBox(width: 48, height: 64, child: Icon(Icons.menu_book)),
                )), title: Text(item.title), subtitle: Text(item.author ?? 'Unknown author'),
                trailing: IconButton(icon: const Icon(Icons.bookmark_remove_outlined), tooltip: 'Remove from library', onPressed: () async {
                  await ref.read(libraryServiceProvider).remove(item.mangaId);
                  ref.invalidate(libraryEntriesProvider);
                }),
              )); },
            ),
      ),
    );
  }
}
