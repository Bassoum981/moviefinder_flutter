import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/app.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';
import 'package:movie_finder/features/movies/presentation/search/search_history_notifier.dart';

import '../../helpers/movie_fixtures.dart';
import '../../helpers/test_overrides.dart';

void main() {
  late MockMovieRepository repo;

  setUp(() {
    repo = MockMovieRepository();
    when(() => anySearch(repo))
        .thenAnswer((_) async => searchPage(['tt1', 'tt2']));
    when(() => repo.getById(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer(
          (inv) async => MovieDetail(
            id: inv.positionalArguments.first as String,
            title: 'Détail',
          ),
        );
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> preferences = const {},
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: await testOverrides(
          repository: repo,
          preferences: preferences,
        ),
        child: const MovieFinderApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('ajout depuis la recherche, visible dans l’onglet Favoris', (
    tester,
  ) async {
    await pumpApp(tester);
    await search(tester, 'film');

    await tester.tap(find.byTooltip('Ajouter « Film tt1 » aux favoris'));
    await tester.pump();
    expect(find.byTooltip('Retirer « Film tt1 » des favoris'), findsOneWidget);

    await openTab(tester, 'Favoris');
    expect(find.text('Film tt1'), findsOneWidget);
    expect(find.text('Film tt2'), findsNothing);
  });

  testWidgets('onglet Favoris vide', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Favoris');

    expect(find.text('Aucun favori'), findsOneWidget);
  });

  testWidgets('glisser pour retirer, puis Annuler', (tester) async {
    final saved =
        '[{"id":"tt1","title":"Film tt1","year":null,"posterUrl":null}]';
    await pumpApp(tester, preferences: {'favorites.v1': saved});
    await openTab(tester, 'Favoris');

    await tester.drag(find.text('Film tt1'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Film tt1'), findsNothing);
    expect(find.text('« Film tt1 » retiré des favoris'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Film tt1'), findsOneWidget);
  });

  testWidgets('cœur sur la fiche détail', (tester) async {
    await pumpApp(tester);
    await search(tester, 'film');
    await tester.tap(find.text('Film tt2'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ajouter « Détail » aux favoris'));
    await tester.pump();
    expect(find.byTooltip('Retirer « Détail » des favoris'), findsOneWidget);

    await openTab(tester, 'Favoris');
    expect(find.text('Détail'), findsOneWidget); // titre issu du détail
  });

  group('historique', () {
    testWidgets('la validation clavier est historisée', (tester) async {
      await pumpApp(tester);
      await search(tester, '  dune ');
      await tester.tap(find.byTooltip('Effacer'));
      await tester.pumpAndSettle();

      expect(find.text('RECHERCHES RÉCENTES'), findsOneWidget);
      expect(find.text('dune'), findsOneWidget);
    });

    testWidgets('toucher une entrée relance la recherche', (tester) async {
      await pumpApp(
        tester,
        preferences: {
          SearchHistoryNotifier.storageKey: ['alien'],
        },
      );

      await tester.tap(find.text('alien'));
      await tester.pumpAndSettle();

      verify(() => anySearch(repo, query: 'alien')).called(1);
      expect(find.text('2 résultats pour « alien »'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'alien',
      );
    });

    testWidgets('retrait d’une entrée et effacement', (tester) async {
      await pumpApp(
        tester,
        preferences: {
          SearchHistoryNotifier.storageKey: ['alien', 'dune'],
        },
      );

      await tester.tap(find.byTooltip('Retirer « alien » de l’historique'));
      await tester.pumpAndSettle();
      expect(find.text('alien'), findsNothing);
      expect(find.text('dune'), findsOneWidget);

      await tester.tap(find.text('Effacer').last);
      await tester.pumpAndSettle();
      expect(find.text('RECHERCHES RÉCENTES'), findsNothing);
      expect(find.text('Recherchez un film'), findsOneWidget);
    });
  });
}
