import '../data/manga_repository.dart';
import '../domain/manga.dart';

/// Catalogue use-cases. The repository can later be replaced by the verified
/// Manga Appparser adapter without changing presentation widgets.
final class MangaCatalogueService {
  const MangaCatalogueService(this._repository);
  final MangaRepository _repository;

  Future<List<Manga>> getCatalogue() => _repository.getCatalogue();
  Future<Manga?> getById(String id) => _repository.getById(id);
}
