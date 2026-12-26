import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../catalogue/application/manga_providers.dart';
import '../catalogue/presentation/manga_card.dart';
import '../library/application/library_providers.dart';
import '../library/domain/library_entry.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _genre = 'All';
  String _sort = 'Popular';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueProvider);
    final savedIds = ref.watch(libraryEntriesProvider).valueOrNull?.map((entry) => entry.mangaId).toSet() ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: catalogue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load catalogue: $error')),
        data: (items) {
          final genres = <String>{'All', ...items.expand((m) => m.genres)}.toList()..sort();
          final filtered = items.where((manga) {
            final matchesQuery = manga.title.toLowerCase().contains(_query.toLowerCase()) ||
                (manga.author ?? '').toLowerCase().contains(_query.toLowerCase());
            final matchesGenre = _genre == 'All' || manga.genres.contains(_genre);
            return matchesQuery && matchesGenre;
          }).toList();

          if (_sort == 'Title A–Z') {
            filtered.sort((a, b) => a.title.compareTo(b.title));
          } else if (_sort == 'Rating') {
            filtered.sort((a, b) => b.rating.compareTo(a.rating));
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search manga or author',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _genre,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Genre',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: genres.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (value) => setState(() => _genre = value ?? 'All'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _sort,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Sort by',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: const ['Popular', 'Rating', 'Title A–Z']
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                              onChanged: (value) => setState(() => _sort = value ?? 'Popular'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('${filtered.length} titles', style: Theme.of(context).textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No manga matches your search.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final manga = filtered[index];
                        final saved = savedIds.contains(manga.id);
                        return MangaCard(
                          manga: manga,
                          isSaved: saved,
                          onTap: () => context.push('/manga/${manga.id}'),
                          onSave: () async {
                            final repository = ref.read(libraryRepositoryProvider);
                            if (saved) {
                              await repository.remove(manga.id);
                            } else {
                              await repository.save(LibraryEntry(mangaId: manga.id, title: manga.title, author: manga.author, coverUrl: manga.coverUrl, sourceId: manga.sourceId, savedAt: DateTime.now()));
                            }
                            ref.invalidate(libraryEntriesProvider);
                          },
                        );
                      },
                      childCount: filtered.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: .57,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
