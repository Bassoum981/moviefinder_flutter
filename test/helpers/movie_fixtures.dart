import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

/// Page de résultats factice (sans affiche : pas de chargement d'image).
SearchResult searchPage(
  List<String> ids, {
  int page = 1,
  int totalPages = 1,
  int? totalResults,
}) {
  return SearchResult(
    page: page,
    totalPages: totalPages,
    totalResults: totalResults ?? ids.length,
    results: [for (final id in ids) MovieSummary(id: id, title: 'Film $id')],
  );
}

/// Stub / vérification de `MovieRepository.search` avec n'importe quels
/// arguments nommés.
Future<SearchResult> anySearch(MockMovieRepository repo, {String? query}) {
  return repo.search(
    query ?? any(),
    year: any(named: 'year'),
    page: any(named: 'page'),
    cancelToken: any(named: 'cancelToken'),
  );
}
