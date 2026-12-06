import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_finder/app.dart';
import 'package:movie_finder/core/error/app_exception.dart';
import 'package:movie_finder/core/translation/translator.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';
import 'package:movie_finder/features/movies/presentation/detail/movie_detail_screen.dart';

import '../../../helpers/fake_translator.dart';
import '../../../helpers/movie_fixtures.dart';

const _inception = MovieDetail(
  id: 'tt1375666',
  title: 'Inception',
  year: 2010,
  rated: 'PG-13',
  runtimeMinutes: 148,
  genres: ['Adventure', 'Sci-Fi'],
  director: 'Christopher Nolan',
  actors: ['Leonardo DiCaprio', 'Elliot Page'],
  plot: 'Dom Cobb is a skilled thief.',
  imdbRating: 8.8,
);

void main() {
  late MockMovieRepository repo;
  late FakeTranslator translator;

  setUp(() {
    repo = MockMovieRepository();
    translator = FakeTranslator();
  });

  List<Override> overrides() => [
    movieRepositoryProvider.overrideWithValue(repo),
    translatorProvider.overrideWithValue(translator),
  ];

  void stubDetail(Future<MovieDetail> Function() answer) {
    when(() => repo.getById(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) => answer());
  }

  Future<void> pumpDetail(WidgetTester tester, {MovieSummary? preview}) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          home: MovieDetailScreen(movieId: 'tt1375666', preview: preview),
        ),
      ),
    );
  }

  testWidgets('affiche le résumé de la liste pendant le chargement', (
    tester,
  ) async {
    final pending = Completer<MovieDetail>();
    stubDetail(() => pending.future);

    await pumpDetail(
      tester,
      preview: const MovieSummary(
        id: 'tt1375666',
        title: 'Inception',
        year: 2010,
      ),
    );

    expect(find.text('Inception'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(_inception);
    await tester.pumpAndSettle();
    expect(find.text('[fr] Dom Cobb is a skilled thief.'), findsOneWidget);
  });

  testWidgets('affiche le détail complet', (tester) async {
    stubDetail(() async => _inception);

    await pumpDetail(tester);
    await tester.pump();

    expect(find.text('Inception'), findsOneWidget);
    expect(find.text('2010  ·  2 h 28  ·  -13 ans'), findsOneWidget);
    expect(find.text('8,8'), findsOneWidget);
    expect(find.text('Aventure'), findsOneWidget);
    expect(find.text('Science-fiction'), findsOneWidget);
    expect(find.text('SYNOPSIS'), findsOneWidget);
    expect(find.text('Christopher Nolan'), findsOneWidget);
    expect(find.text('Leonardo DiCaprio, Elliot Page'), findsOneWidget);
  });

  testWidgets('masque les champs absents', (tester) async {
    stubDetail(
      () async => const MovieDetail(id: 'tt1375666', title: 'Inconnu'),
    );

    await pumpDetail(tester);
    await tester.pump();

    expect(find.text('Inconnu'), findsOneWidget);
    expect(find.text('SYNOPSIS'), findsNothing);
    expect(find.text('RÉALISATION'), findsNothing);
    expect(find.text('DISTRIBUTION'), findsNothing);
    expect(find.text('SORTIE'), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
  });

  testWidgets('404 : introuvable, sans bouton Réessayer', (tester) async {
    stubDetail(() async => throw const NotFoundException());

    await pumpDetail(tester);
    await tester.pump();

    expect(find.text('Introuvable'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    verify(() => repo.getById(any(), cancelToken: any(named: 'cancelToken')))
        .called(1); // pas de relance automatique
  });

  testWidgets('erreur réseau puis Réessayer', (tester) async {
    var calls = 0;
    stubDetail(() async {
      if (calls++ == 0) throw const NetworkException();
      return _inception;
    });

    await pumpDetail(tester);
    await tester.pump();
    expect(find.text('Hors connexion'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Christopher Nolan'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('navigation depuis la recherche puis retour', (tester) async {
    when(() => anySearch(repo))
        .thenAnswer((_) async => searchPage(['tt1375666']));
    stubDetail(() async => _inception);

    await tester.pumpWidget(
      ProviderScope(overrides: overrides(), child: const MovieFinderApp()),
    );
    await tester.enterText(find.byType(TextField), 'inception');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    await tester.tap(find.text('Film tt1375666'));
    await tester.pumpAndSettle();

    expect(find.byType(MovieDetailScreen), findsOneWidget);
    expect(find.text('Christopher Nolan'), findsOneWidget);
    verify(
      () => repo.getById('tt1375666', cancelToken: any(named: 'cancelToken')),
    ).called(1);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(MovieDetailScreen), findsNothing);
    expect(find.text('Film tt1375666'), findsOneWidget);
  });

  group('traduction du synopsis', () {
    testWidgets("affiche la traduction et permet de voir l'original", (
      tester,
    ) async {
      stubDetail(() async => _inception);

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('[fr] Dom Cobb is a skilled thief.'), findsOneWidget);
      expect(find.text('Traduit automatiquement par Google'), findsOneWidget);

      await tester.tap(find.text("Voir l'original"));
      await tester.pumpAndSettle();

      expect(find.text('Dom Cobb is a skilled thief.'), findsOneWidget);
      expect(find.text('Texte original (anglais)'), findsOneWidget);
    });

    testWidgets("affiche l'original pendant la traduction", (tester) async {
      final pending = Completer<void>();
      translator = FakeTranslator(pending: pending.future);
      stubDetail(() async => _inception);

      await pumpDetail(tester);
      await tester.pump();

      expect(find.text('Dom Cobb is a skilled thief.'), findsOneWidget);
      expect(find.text('Traduction en cours…'), findsOneWidget);

      pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('[fr] Dom Cobb is a skilled thief.'), findsOneWidget);
    });

    testWidgets("échec : garde l'original avec une mention", (tester) async {
      translator = FakeTranslator(fail: true);
      stubDetail(() async => _inception);

      await pumpDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('Dom Cobb is a skilled thief.'), findsOneWidget);
      expect(
        find.text('Traduction indisponible, texte original affiché.'),
        findsOneWidget,
      );
      expect(translator.calls, 1, reason: 'pas de relance automatique');
    });
  });
}
