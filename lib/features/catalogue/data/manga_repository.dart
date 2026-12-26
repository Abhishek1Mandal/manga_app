import '../domain/manga.dart';

abstract interface class MangaRepository {
  Future<List<Manga>> getCatalogue();
  Future<Manga?> getById(String id);
}

/// Temporary catalogue data used to build and test the Flutter experience.
/// Replace this implementation with the verified Manga Appparser adapter.
class DemoMangaRepository implements MangaRepository {
  static const _items = <Manga>[
    Manga(
      id: 'solo-leveling',
      title: 'Solo Leveling',
      author: 'Chugong',
      description: 'A hunter who was once considered the weakest begins to grow stronger after receiving a mysterious system.',
      coverUrl: 'https://cdn.myanimelist.net/images/manga/3/222295.jpg',
      genres: ['Action', 'Fantasy', 'Adventure'],
      status: 'Completed',
      rating: 9.2,
      latestChapter: 'Chapter 200',
      chapterCount: 200,
    ),
    Manga(
      id: 'one-piece',
      title: 'One Piece',
      author: 'Eiichiro Oda',
      description: 'A young pirate sets out to find the legendary treasure and become the Pirate King.',
      coverUrl: 'https://cdn.myanimelist.net/images/manga/2/253146.jpg',
      genres: ['Adventure', 'Comedy', 'Fantasy'],
      status: 'Ongoing',
      rating: 9.1,
      latestChapter: 'Chapter 1170',
      chapterCount: 1170,
    ),
    Manga(
      id: 'berserk',
      title: 'Berserk',
      author: 'Kentaro Miura',
      description: 'A lone mercenary travels through a brutal world shaped by war, ambition and supernatural forces.',
      coverUrl: 'https://cdn.myanimelist.net/images/manga/1/157897.jpg',
      genres: ['Action', 'Drama', 'Dark Fantasy'],
      status: 'Ongoing',
      rating: 9.4,
      latestChapter: 'Chapter 376',
      chapterCount: 376,
    ),
    Manga(
      id: 'blue-lock',
      title: 'Blue Lock',
      author: 'Muneyuki Kaneshiro',
      description: 'Strikers compete in an intense program designed to create the ultimate Japanese football forward.',
      coverUrl: null,
      genres: ['Sports', 'Drama'],
      status: 'Ongoing',
      rating: 8.5,
      latestChapter: 'Latest chapter',
      chapterCount: 300,
    ),
    Manga(
      id: 'spy-family',
      title: 'Spy x Family',
      author: 'Tatsuya Endo',
      description: 'A spy, an assassin and a telepath form an unusual family while hiding their true identities.',
      coverUrl: 'https://cdn.myanimelist.net/images/manga/3/234776.jpg',
      genres: ['Comedy', 'Action', 'Slice of Life'],
      status: 'Ongoing',
      rating: 8.7,
      latestChapter: 'Latest chapter',
      chapterCount: 120,
    ),
    Manga(
      id: 'vinland-saga',
      title: 'Vinland Saga',
      author: 'Makoto Yukimura',
      description: 'A young warrior searches for meaning in a world of Vikings, conflict and discovery.',
      coverUrl: 'https://cdn.myanimelist.net/images/manga/2/188925.jpg',
      genres: ['Action', 'Drama', 'Historical'],
      status: 'Completed',
      rating: 9.0,
      latestChapter: 'Chapter 220',
      chapterCount: 220,
    ),
  ];

  @override
  Future<List<Manga>> getCatalogue() async => _items;

  @override
  Future<Manga?> getById(String id) async {
    for (final manga in _items) {
      if (manga.id == id) return manga;
    }
    return null;
  }
}
