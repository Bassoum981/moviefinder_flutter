import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/core/error/app_exception.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:movie_finder/features/movies/presentation/search/movie_search_notifier.dart';
import 'package:movie_finder/features/movies/presentation/search/search_screen.dart';

import '../../../helpers/movie_fixtures.dart';

void main() {
  late MockMovieRepository repo;

  setUp(() => repo = MockMovieRepository());

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [movieRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
  }

  Future<void> typeAndWait(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(MovieSearchNotifier.debounceDuration);
    await tester.pump();
  }

  testWidgets("affiche l'invite au démarrage", (tester) async {
    await pumpScreen(tester);

    expect(find.text('Recherchez un film'), findsOneWidget);
  });

  testWidgets('pas de recherche automatique sous 3 caractères', (tester) async {
    await pumpScreen(tester);

    await typeAndWait(tester, 'ab');

    verifyZeroInteractions(repo);
    expect(find.text('Recherchez un film'), findsOneWidget);
  });

  testWidgets('recherche après le debounce et affiche les résultats', (
    tester,
  ) async {
    when(() => anySearch(repo))
        .thenAnswer((_) async => searchPage(['tt1', 'tt2'], totalResults: 2));
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'dun');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pump(MovieSearchNotifier.debounceDuration);
    await tester.pump();

    verify(() => anySearch(repo, query: 'dune')).called(1);
    verifyNever(() => anySearch(repo, query: 'dun'));
    expect(find.text('2 résultats pour « dune »'), findsOneWidget);
    expect(find.text('Film tt1'), findsOneWidget);
    expect(find.text('Film tt2'), findsOneWidget);
  });

  testWidgets('la touche Rechercher lance une saisie courte', (tester) async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'up');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    verify(() => anySearch(repo, query: 'up')).called(1);
    expect(find.text('1 résultat pour « up »'), findsOneWidget);
  });

  testWidgets('aucun résultat', (tester) async {
    when(() => anySearch(repo))
        .thenAnswer((_) async => searchPage([], totalPages: 0));
    await pumpScreen(tester);

    await typeAndWait(tester, 'zzzzzz');

    expect(find.text('Aucun résultat'), findsOneWidget);
  });

  testWidgets('erreur réseau : bouton Réessayer', (tester) async {
    var calls = 0;
    when(() => anySearch(repo)).thenAnswer((_) async {
      if (calls++ == 0) throw const NetworkException();
      return searchPage(['tt1']);
    });
    await pumpScreen(tester);

    await typeAndWait(tester, 'dune');
    expect(find.text('Hors connexion'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();

    expect(find.text('Film tt1'), findsOneWidget);
  });

  testWidgets('quota atteint : pas de bouton Réessayer', (tester) async {
    when(() => anySearch(repo)).thenThrow(const QuotaExceededException());
    await pumpScreen(tester);

    await typeAndWait(tester, 'dune');

    expect(find.text('Quota atteint'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('charge la page suivante en fin de liste', (tester) async {
    when(
      () => repo.search(
        any(),
        year: any(named: 'year'),
        page: 1,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => searchPage(['tt1', 'tt2'], totalPages: 2, totalResults: 3),
    );
    when(
      () => repo.search(
        any(),
        year: any(named: 'year'),
        page: 2,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => searchPage(['tt3'], page: 2, totalPages: 2, totalResults: 3),
    );
    await pumpScreen(tester);

    await typeAndWait(tester, 'dune');
    await tester.pump(); // pied de liste visible → page 2

    expect(find.text('Film tt3'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets("le filtre d'année relance la recherche", (tester) async {
    when(() => anySearch(repo)).thenAnswer((_) async => searchPage(['tt1']));
    await pumpScreen(tester);
    await typeAndWait(tester, 'dune');

    await tester.tap(find.text('Toutes les années'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('2021'),
      200,
      scrollable: find.descendant(
        of: find.byType(YearPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('2021'));
    await tester.pumpAndSettle();

    verify(
      () => repo.search(
        'dune',
        year: 2021,
        page: 1,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).called(1);
    expect(find.text('2021'), findsOneWidget); // libellé du filtre
  });
}
