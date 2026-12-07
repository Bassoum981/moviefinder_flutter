// Génère les captures d'écran du README (docs/screenshots/).
//
// Pilote la vraie application contre le backend configuré dans `.env` :
// quelques requêtes seulement (1 recherche, 1 fiche). Favoris et historique
// sont simulés en mémoire : le stockage réel de l'app n'est pas modifié.
//
//   flutter drive \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/screenshots_test.dart \
//     --dart-define-from-file=.env -d <simulateur>

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie_finder/app.dart';
import 'package:movie_finder/core/config/env.dart';
import 'package:movie_finder/core/storage/preferences.dart';
import 'package:movie_finder/features/movies/presentation/search/search_history_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _query = 'inception';
const _movieTitle = 'Inception';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Laisse s'écouler du temps réel (réseau, images) en continuant à rendre.
  Future<void> wait(WidgetTester tester, Duration duration) async {
    final end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Attend qu'un élément apparaisse (échec explicite après [timeout]).
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final end = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        fail('Délai dépassé en attendant : $finder');
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await wait(tester, const Duration(milliseconds: 800));
    await binding.takeScreenshot(name);
  }

  testWidgets('captures du README', (tester) async {
    Env.validate();
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();

    SharedPreferences.setMockInitialValues({
      SearchHistoryNotifier.storageKey: ['Interstellar', 'Dune', 'Alien'],
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MovieFinderApp(),
      ),
    );
    await waitFor(tester, find.text('RECHERCHES RÉCENTES'));
    await capture(tester, '01-accueil');

    // Résultats (recherche automatique après le debounce).
    await tester.enterText(find.byType(TextField), _query);
    await waitFor(tester, find.textContaining('pour « $_query »'));
    await wait(tester, const Duration(seconds: 4)); // affiches
    // Quelques favoris pour l'écran dédié.
    for (var i = 0; i < 3; i++) {
      final hearts = find.byIcon(Icons.favorite_border_rounded);
      if (hearts.evaluate().isEmpty) break;
      await tester.tap(hearts.first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await capture(tester, '02-resultats');

    // Fiche détail, avec le synopsis traduit sur l'appareil.
    await tester.tap(find.text(_movieTitle).first);
    await waitFor(tester, find.text('SYNOPSIS'));
    await waitFor(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data == 'Traduit automatiquement par Google' ||
                w.data == 'Traduction indisponible, texte original affiché.'),
      ),
      timeout: const Duration(minutes: 2), // 1er lancement : modèle ≈ 30 Mo
    );
    await wait(tester, const Duration(seconds: 2));
    await capture(tester, '03-detail');

    // Filtre par année.
    await tester.tap(find.byType(BackButton));
    await wait(tester, const Duration(seconds: 1));
    await tester.tap(find.text('Toutes les années'));
    await waitFor(tester, find.text('Année de sortie'));
    await capture(tester, '04-filtre-annee');
    await tester.tap(find.text('Annuler'));
    await wait(tester, const Duration(milliseconds: 500));

    // Favoris.
    await tester.tap(find.text('Favoris').last);
    await waitFor(tester, find.byIcon(Icons.favorite_rounded));
    await wait(tester, const Duration(seconds: 2));
    await capture(tester, '05-favoris');

    // À propos (depuis l'onglet Recherche).
    await tester.tap(find.text('Recherche').last);
    await wait(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('À propos'));
    await waitFor(tester, find.text('DONNÉES'));
    await capture(tester, '06-a-propos');
  });
}
