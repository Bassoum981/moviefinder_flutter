import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/core/error/app_exception.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';
import 'package:movie_finder/features/movies/presentation/search/movie_search_notifier.dart';
import 'package:movie_finder/features/movies/presentation/search/search_state.dart';

import '../../../helpers/movie_fixtures.dart';

void main() {
  late MockMovieRepository repo;
  late ProviderContainer container;

  MovieSearchNotifier notifier() =>
      container.read(movieSearchProvider.notifier);
  SearchState state() => container.read(movieSearchProvider);

  setUp(() {
    repo = MockMovieRepository();
    container = ProviderContainer.test(
      overrides: [movieRepositoryProvider.overrideWithValue(repo)],
    );
  });

  test('submit charge la première page', () async {
    when(() => anySearch(repo)).thenAnswer(
      (_) async => searchPage(['tt1', 'tt2'], totalPages: 3, totalResults: 25),
    );

    notifier().submit('  inception ');
    expect(state().isLoading, isTrue);
    await pumpEventQueue();

    expect(state().query, 'inception');
    expect(state().isLoading, isFalse);
    expect(state().movies.map((m) => m.id), ['tt1', 'tt2']);
    expect(state().totalResults, 25);
    expect(state().hasMore, isTrue);
  });

  test('submit accepte une saisie courte (pas de minimum)', () async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));

    notifier().submit('up');
    await pumpEventQueue();

    verify(() => anySearch(repo, query: 'up')).called(1);
  });

  test('ne relance pas une recherche déjà affichée', () async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));

    notifier().submit('dune');
    await pumpEventQueue();
    notifier().submit('dune ');
    await pumpEventQueue();

    verify(() => anySearch(repo)).called(1);
  });

  test(
    'réutilise le cache mémoire (aucun appel pour une recherche déjà faite)',
    () async {
      when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));

      notifier().submit('dune');
      await pumpEventQueue();
      notifier().submit('alien');
      await pumpEventQueue();
      notifier().submit('Dune');
      await pumpEventQueue();

      verify(() => anySearch(repo, query: 'dune')).called(1);
      verify(() => anySearch(repo, query: 'alien')).called(1);
      verifyNever(() => anySearch(repo, query: 'Dune'));
      expect(state().query, 'Dune');
      expect(state().movies, hasLength(1));
    },
  );

  test("ignore la réponse d'une recherche remplacée", () async {
    final slow = Completer<SearchResult>();
    when(() => anySearch(repo, query: 'old')).thenAnswer((_) => slow.future);
    when(() => anySearch(repo, query: 'new'))
        .thenAnswer((_) async => searchPage(['ttNew']));

    notifier().submit('old');
    notifier().submit('new');
    await pumpEventQueue();
    slow.complete(searchPage(['ttOld']));
    await pumpEventQueue();

    expect(state().query, 'new');
    expect(state().movies.single.id, 'ttNew');
  });

  test('une requête annulée ne produit pas d’erreur', () async {
    when(() => anySearch(repo)).thenThrow(const RequestCancelledException());

    notifier().submit('dune');
    await pumpEventQueue();

    expect(state().error, isNull);
  });

  test('erreur puis retry', () async {
    var calls = 0;
    when(() => anySearch(repo)).thenAnswer((_) async {
      if (calls++ == 0) throw const NetworkException();
      return searchPage(['tt1']);
    });

    notifier().submit('dune');
    await pumpEventQueue();
    expect(state().error, isA<NetworkException>());

    await notifier().retry();
    expect(state().error, isNull);
    expect(state().movies, hasLength(1));
  });

  group('pagination', () {
    setUp(() {
      when(
        () => repo.search(
          any(),
          year: any(named: 'year'),
          page: 1,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => searchPage(['tt1', 'tt2'], totalPages: 2));
    });

    test('ajoute la page suivante en dédoublonnant', () async {
      when(
        () => repo.search(
          any(),
          year: any(named: 'year'),
          page: 2,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => searchPage(['tt2', 'tt3'], page: 2, totalPages: 2),
      );

      notifier().submit('dune');
      await pumpEventQueue();
      await notifier().loadMore();

      expect(state().movies.map((m) => m.id), ['tt1', 'tt2', 'tt3']);
      expect(state().page, 2);
      expect(state().hasMore, isFalse);

      await notifier().loadMore(); // plus rien à charger
      verify(() => anySearch(repo)).called(2);
    });

    test('erreur de page suivante puis retryLoadMore', () async {
      var calls = 0;
      when(
        () => repo.search(
          any(),
          year: any(named: 'year'),
          page: 2,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async {
        if (calls++ == 0) throw const UpstreamUnavailableException();
        return searchPage(['tt3'], page: 2, totalPages: 2);
      });

      notifier().submit('dune');
      await pumpEventQueue();
      await notifier().loadMore();

      expect(state().loadMoreError, isA<UpstreamUnavailableException>());
      expect(state().movies, hasLength(2), reason: 'résultats conservés');

      await notifier().loadMore(); // bloqué tant que l'erreur n'est pas levée
      expect(calls, 1);

      await notifier().retryLoadMore();
      expect(state().loadMoreError, isNull);
      expect(state().movies, hasLength(3));
    });
  });

  test("setYear relance la recherche courante avec l'année", () async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));

    notifier().submit('dune');
    await pumpEventQueue();
    notifier().setYear(2021);
    await pumpEventQueue();

    verify(
      () => repo.search(
        'dune',
        year: 2021,
        page: 1,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).called(1);
    expect(state().year, 2021);
  });

  test("setYear sans recherche mémorise seulement l'année", () {
    notifier().setYear(1999);

    expect(state().year, 1999);
    verifyZeroInteractions(repo);
  });

  test("vider la saisie réinitialise l'état en gardant l'année", () async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));
    notifier().setYear(2021);
    notifier().submit('dune');
    await pumpEventQueue();

    notifier().onQueryChanged('   ');

    expect(state().query, isEmpty);
    expect(state().movies, isEmpty);
    expect(state().year, 2021);
  });

  test('hasMore plafonné à la page maximale de l’API', () async {
    when(() => anySearch(repo)).thenAnswer(
      (_) async => searchPage(
        ['tt1'],
        page: MovieRepository.maxPage,
        totalPages: MovieRepository.maxPage + 50,
      ),
    );

    notifier().submit('a');
    await pumpEventQueue();

    expect(state().hasMore, isFalse);
  });
}
