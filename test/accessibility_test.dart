import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/app.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';
import 'package:movie_finder/features/movies/presentation/search/search_history_notifier.dart';

import 'helpers/movie_fixtures.dart';
import 'helpers/test_overrides.dart';

const _detail = MovieDetail(
  id: 'tt1',
  title: 'Un titre de film assez long pour passer sur plusieurs lignes',
  year: 2010,
  rated: 'PG-13',
  runtimeMinutes: 148,
  genres: ['Adventure', 'Sci-Fi', 'Thriller', 'Drama'],
  director: 'Christopher Nolan',
  actors: ['Leonardo DiCaprio', 'Joseph Gordon-Levitt', 'Elliot Page'],
  plot: 'Dom Cobb is a skilled thief.',
  imdbRating: 8.8,
);

void main() {
  late MockMovieRepository repo;

  setUp(() {
    repo = MockMovieRepository();
    when(() => anySearch(repo)).thenAnswer(
      (_) async => searchPage(['tt1', 'tt2', 'tt3'], totalResults: 3),
    );
    when(() => repo.getById(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => _detail);
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    double textScale = 1,
    Map<String, Object> preferences = const {},
  }) async {
    final overrides = await testOverrides(
      repository: repo,
      preferences: preferences,
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: ProviderScope(
          overrides: overrides,
          child: const MovieFinderApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> showResults(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'film');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  Future<void> openDetail(WidgetTester tester) async {
    await showResults(tester);
    await tester.tap(find.text('Film tt1'));
    await tester.pumpAndSettle();
  }

  Future<void> expectGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  group('règles d’accessibilité', () {
    testWidgets('accueil avec historique', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        preferences: {
          SearchHistoryNotifier.storageKey: ['dune'],
        },
      );
      await expectGuidelines(tester);
      handle.dispose();
    });

    testWidgets('résultats de recherche', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester);
      await showResults(tester);
      await expectGuidelines(tester);
      handle.dispose();
    });

    testWidgets('fiche détail', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester);
      await openDetail(tester);
      await expectGuidelines(tester);
      handle.dispose();
    });
  });

  testWidgets('règles d’accessibilité : page À propos', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tester.tap(find.byTooltip('À propos'));
    await tester.pumpAndSettle();
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('texte agrandi (200 %) : page À propos', (tester) async {
    await pumpApp(tester, textScale: 2);
    await tester.tap(find.byTooltip('À propos'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('lecteur d’écran', () {
    testWidgets('un résultat est lu en une seule fois (titre, année)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      when(() => anySearch(repo)).thenAnswer(
        (_) async => const SearchResult(
          page: 1,
          totalPages: 1,
          totalResults: 1,
          results: [MovieSummary(id: 'tt1', title: 'Dune', year: 2021)],
        ),
      );
      await pumpApp(tester);
      await showResults(tester);

      expect(find.bySemanticsLabel(RegExp(r'^Dune, 2021$')), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ajouter « Dune » aux favoris'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('texte agrandi (200 %)', () {
    testWidgets('résultats sans débordement', (tester) async {
      await pumpApp(tester, textScale: 2);
      await showResults(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fiche détail sans débordement', (tester) async {
      await pumpApp(tester, textScale: 2);
      await openDetail(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('onglet favoris vide sans débordement', (tester) async {
      await pumpApp(tester, textScale: 2);
      await tester.tap(find.text('Favoris').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
