import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/source_providers.dart';
import '../domain/parser_contracts.dart';

class SourceSearchScreen extends ConsumerStatefulWidget {
  const SourceSearchScreen({super.key, required this.sourceId});
  final String sourceId;

  @override
  ConsumerState<SourceSearchScreen> createState() => _SourceSearchScreenState();
}

class _SourceSearchScreenState extends ConsumerState<SourceSearchScreen> {
  final _controller = TextEditingController();
  List<ParserMangaItem> _items = [];
  bool _loading = false;
  String? _error;
  int _page = 0;
  bool _hasMore = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search({bool nextPage = false}) async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      if (!nextPage) {
        _page = 0;
        _hasMore = true;
        _items = [];
      }
    });
    try {
      final results = await ref.read(mangaParserProvider).search(
        SourceSearchRequest(
          query: query,
          sourceId: widget.sourceId,
          page: nextPage ? _page + 1 : 1,
        ),
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage ? _page + 1 : 1;
        _hasMore = results.isNotEmpty;
        _items = nextPage ? [..._items, ...results] : results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sources = ref.watch(mangaSourcesProvider);
    final matchingSources = sources.valueOrNull?.where((s) => s.id == widget.sourceId).toList() ?? const <MangaSource>[];
    final source = matchingSources.isEmpty ? null : matchingSources.first;

    return Scaffold(
      appBar: AppBar(title: Text(source?.name ?? 'Source search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search manga in ${source?.name ?? "this source"}',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _loading ? null : () => _search(),
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          Expanded(
            child: _items.isEmpty && !_loading
                ? const Center(child: Text('Search this source to see live manga results.'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: .58,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: _items.length + (_items.isNotEmpty && _hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _items.length && _hasMore) {
                        return Center(
                          child: OutlinedButton(
                            onPressed: _loading ? null : () => _search(nextPage: true),
                            child: const Text('Load more'),
                          ),
                        );
                      }
                      final manga = _items[index];
                      return InkWell(
                        onTap: () => context.push(
                          '/sources/${Uri.encodeComponent(widget.sourceId)}/manga/${Uri.encodeComponent(manga.id)}',
                        ),
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: manga.coverUrl == null
                                      ? const ColoredBox(
                                          color: Color(0xFFE8E8E8),
                                          child: Icon(Icons.menu_book, size: 42),
                                        )
                                      : CachedNetworkImage(
                                          imageUrl: manga.coverUrl!,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) => const ColoredBox(
                                            color: Color(0xFFE8E8E8),
                                            child: Icon(Icons.menu_book, size: 42),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(manga.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(manga.authors.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ParserMangaDetailsScreen extends ConsumerStatefulWidget {
  const ParserMangaDetailsScreen({super.key, required this.sourceId, required this.mangaId});
  final String sourceId;
  final String mangaId;

  @override
  ConsumerState<ParserMangaDetailsScreen> createState() => _ParserMangaDetailsScreenState();
}

class _ParserMangaDetailsScreenState extends ConsumerState<ParserMangaDetailsScreen> {
  late Future<(ParserMangaItem?, List<ParserChapter>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(ParserMangaItem?, List<ParserChapter>)> _load() async {
    final parser = ref.read(mangaParserProvider);
    final details = await parser.getMangaDetails(widget.sourceId, widget.mangaId);
    final chapters = await parser.getChapters(widget.sourceId, widget.mangaId);
    return (details, chapters);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manga details')),
    body: FutureBuilder<(ParserMangaItem?, List<ParserChapter>)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
        final manga = snapshot.data!.$1;
        final chapters = snapshot.data!.$2;
        if (manga == null) return const Center(child: Text('Manga details unavailable.'));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if ((manga.largeCoverUrl ?? manga.coverUrl) != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CachedNetworkImage(
                  imageUrl: manga.largeCoverUrl ?? manga.coverUrl!,
                  height: 230,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 12),
            Text(manga.title, style: Theme.of(context).textTheme.headlineSmall),
            if (manga.authors.isNotEmpty) Text(manga.authors.join(', ')),
            if (manga.status != null) Text(manga.status!),
            if (manga.tags.isNotEmpty) Text(manga.tags.join(' • ')),
            if (manga.description?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text(manga.description!),
            ],
            const SizedBox(height: 18),
            Text('Chapters (${chapters.length})', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (chapters.isEmpty) const Text('This source did not return chapters.'),
            ...chapters.map((chapter) => Card(
              child: ListTile(
                title: Text(chapter.displayTitle),
                subtitle: Text([
                  if (chapter.scanlator?.isNotEmpty == true) chapter.scanlator!,
                  if (chapter.branch?.isNotEmpty == true) chapter.branch!,
                ].join(' • ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '/sources/${Uri.encodeComponent(widget.sourceId)}/manga/${Uri.encodeComponent(widget.mangaId)}/chapter/${Uri.encodeComponent(chapter.id)}',
                ),
              ),
            )),
          ],
        );
      },
    ),
  );
}

class ParserChapterReaderScreen extends ConsumerStatefulWidget {
  const ParserChapterReaderScreen({super.key, required this.sourceId, required this.chapterId});
  final String sourceId;
  final String chapterId;

  @override
  ConsumerState<ParserChapterReaderScreen> createState() => _ParserChapterReaderScreenState();
}

class _ParserChapterReaderScreenState extends ConsumerState<ParserChapterReaderScreen> {
  late Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(mangaParserProvider).getPageUrls(widget.sourceId, widget.chapterId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chapter reader')),
    body: FutureBuilder<List<String>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
        final pages = snapshot.data ?? const [];
        if (pages.isEmpty) return const Center(child: Text('No pages returned by this parser.'));
        return ListView.builder(
          itemCount: pages.length,
          itemBuilder: (context, index) {
            final url = pages[index];
            if (url.startsWith('data:text/html')) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('This is a text chapter. HTML rendering will be added to the reader feature.'),
              );
            }
            return CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.fitWidth,
              placeholder: (_, __) => const SizedBox(
                height: 240,
                child: Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => const SizedBox(
                height: 180,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            );
          },
        );
      },
    ),
  );
}

/// Loads manga artwork through the parser's own OkHttp interceptor, preserving
/// source-specific headers, cookies and image descrambling logic.
class ParserImage extends ConsumerStatefulWidget {
  const ParserImage({
    super.key,
    required this.sourceId,
    required this.imageUrl,
    this.fit = BoxFit.contain,
    this.height,
  });

  final String sourceId;
  final String imageUrl;
  final BoxFit fit;
  final double? height;

  @override
  ConsumerState<ParserImage> createState() => _ParserImageState();
}

class _ParserImageState extends ConsumerState<ParserImage> {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _load();
  }

  @override
  void didUpdateWidget(covariant ParserImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sourceId != widget.sourceId || oldWidget.imageUrl != widget.imageUrl) {
      _imageFuture = _load();
    }
  }

  Future<Uint8List> _load() =>
      ref.read(mangaParserProvider).loadImage(widget.sourceId, widget.imageUrl);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        width: double.infinity,
        child: FutureBuilder<Uint8List>(
          future: _imageFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return const Center(child: Icon(Icons.broken_image_outlined, size: 38));
            }
            return Image.memory(
              snapshot.data!,
              fit: widget.fit,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) =>
                  const Center(child: Icon(Icons.broken_image_outlined, size: 38)),
            );
          },
        ),
      );
}
