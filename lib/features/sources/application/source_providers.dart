import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/native_manga_parser.dart';
import '../domain/parser_contracts.dart';

final mangaParserProvider = Provider<MangaParser>((ref) => NativeMangaParser());

final parserCapabilitiesProvider = FutureProvider<ParserCapabilities>(
  (ref) => ref.watch(mangaParserProvider).getCapabilities(),
);

final mangaSourcesProvider = FutureProvider<List<MangaSource>>(
  (ref) => ref.watch(mangaParserProvider).getSources(),
);
