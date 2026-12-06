import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/core/error/app_exception.dart';
import 'package:movie_finder/features/movies/data/movie_api.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';

class _MockMovieApi extends Mock implements MovieApi {}

const _emptyPage = SearchResult(page: 1, totalPages: 0, totalResults: 0);

void main() {
  late _MockMovieApi api;
  late MovieRepository repository;

  setUp(() {
    api = _MockMovieApi();
    repository = MovieRepository(api);
    when(
      () => api.search(
        query: any(named: 'query'),
        year: any(named: 'year'),
        page: any(named: 'page'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => _emptyPage);
  });

  group('search', () {
    test('nettoie la saisie avant appel', () async {
      await repository.search('  inception  ', year: 2010, page: 2);

      verify(() => api.search(query: 'inception', year: 2010, page: 2))
          .called(1);
    });

    test('retire les caractères invisibles et normalise les espaces', () async {
      await repository.search('\u200Fprison   break\u200B ');

      verify(() => api.search(query: 'prison break', year: null, page: 1))
          .called(1);
    });

    test('saisie uniquement invisible → InvalidRequestException', () async {
      await expectLater(
        repository.search('\u200F\u200B'),
        throwsA(isA<InvalidRequestException>()),
      );
      verifyZeroInteractions(api);
    });

    final invalid = <String, Future<SearchResult> Function(MovieRepository)>{
      'saisie vide': (r) => r.search('   '),
      'saisie trop longue': (r) => r.search('a' * 101),
      'année trop ancienne': (r) => r.search('x', year: 1873),
      'année trop lointaine': (r) => r.search('x', year: 2101),
      'page 0': (r) => r.search('x', page: 0),
      'page 101': (r) => r.search('x', page: 101),
    };

    invalid.forEach((name, call) {
      test('$name → InvalidRequestException sans appel réseau', () async {
        await expectLater(
          call(repository),
          throwsA(isA<InvalidRequestException>()),
        );
        verifyZeroInteractions(api);
      });
    });

    test('accepte les bornes', () async {
      await repository.search('a' * 100, year: 1874, page: 100);
      await repository.search('x', year: 2100, page: 1);
      verify(
        () => api.search(
          query: any(named: 'query'),
          year: any(named: 'year'),
          page: any(named: 'page'),
        ),
      ).called(2);
    });
  });

  group('getById', () {
    test('rejette un identifiant mal formé sans appel réseau', () async {
      for (final id in [
        '',
        'tt123',
        'tt12345678901',
        'nm1375666',
        'tt137566a',
      ]) {
        await expectLater(
          repository.getById(id),
          throwsA(isA<InvalidRequestException>()),
          reason: id,
        );
      }
      verifyZeroInteractions(api);
    });

    test('délègue un identifiant valide', () async {
      const movie = MovieDetail(id: 'tt1375666', title: 'Inception');
      when(
        () => api.getById('tt1375666', cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => movie);

      expect(await repository.getById('tt1375666'), movie);
    });
  });
}
