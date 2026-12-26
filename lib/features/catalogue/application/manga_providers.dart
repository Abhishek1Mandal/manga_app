import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/manga_repository.dart';
import '../domain/manga.dart';
import 'manga_catalogue_service.dart';

final mangaRepositoryProvider = Provider<MangaRepository>((ref) {
  return DemoMangaRepository();
});

final mangaCatalogueServiceProvider = Provider<MangaCatalogueService>((ref) {
  return MangaCatalogueService(ref.watch(mangaRepositoryProvider));
});

final catalogueProvider = FutureProvider<List<Manga>>((ref) {
  return ref.watch(mangaCatalogueServiceProvider).getCatalogue();
});

final mangaByIdProvider = FutureProvider.family<Manga?, String>((ref, id) {
  return ref.watch(mangaCatalogueServiceProvider).getById(id);
});
