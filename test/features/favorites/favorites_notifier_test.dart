import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_finder/core/storage/preferences.dart';
import 'package:movie_finder/features/favorites/favorites_notifier.dart';
import 'package:movie_finder/features/movies/domain/movie.dart';
import 'package:movie_finder/features/movies/presentation/search/search_history_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dune = MovieSummary(id: 'tt1160419', title: 'Dune', year: 2021);
const _alien = MovieSummary(id: 'tt0078748', title: 'Alien', year: 1979);

Future<ProviderContainer> _container([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer.test(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  group('favoris', () {
    test('ajout en tête, toggle, retrait', () async {
      final c = await _container();
      final favorites = c.read(favoritesProvider.notifier);

      favorites.toggle(_dune);
      favorites.toggle(_alien);
      expect(c.read(favoritesProvider).map((m) => m.id), [_alien.id, _dune.id]);
      expect(c.read(isFavoriteProvider(_dune.id)), isTrue);

      favorites.toggle(_dune);
      expect(c.read(favoritesProvider), [_alien]);
      expect(c.read(isFavoriteProvider(_dune.id)), isFalse);
    });

    test('pas de doublon', () async {
      final c = await _container();
      c.read(favoritesProvider.notifier)
        ..add(_dune)
        ..add(_dune);
      expect(c.read(favoritesProvider), hasLength(1));
    });

    test('réinsertion à la position d’origine (annulation)', () async {
      final c = await _container();
      final favorites = c.read(favoritesProvider.notifier)
        ..add(_dune)
        ..add(_alien); // [alien, dune]
      favorites.remove(_dune.id);
      favorites.add(_dune, index: 1);
      expect(c.read(favoritesProvider), [_alien, _dune]);
    });

    test('persistés entre deux lancements', () async {
      final first = await _container();
      first.read(favoritesProvider.notifier).add(_dune);
      final saved = (await SharedPreferences.getInstance()).getString(
        FavoritesNotifier.storageKey,
      )!;

      final second = await _container({FavoritesNotifier.storageKey: saved});
      expect(second.read(favoritesProvider), [_dune]);
    });

    test('données corrompues → liste vide sans plantage', () async {
      final c = await _container({FavoritesNotifier.storageKey: '{oops'});
      expect(c.read(favoritesProvider), isEmpty);
    });
  });

  group('historique', () {
    test('plus récent en tête, sans doublon (casse ignorée)', () async {
      final c = await _container();
      c.read(searchHistoryProvider.notifier)
        ..add('dune')
        ..add('alien')
        ..add('Dune');
      expect(c.read(searchHistoryProvider), ['Dune', 'alien']);
    });

    test('limité à ${SearchHistoryNotifier.maxEntries} entrées', () async {
      final c = await _container();
      final history = c.read(searchHistoryProvider.notifier);
      for (var i = 0; i < 15; i++) {
        history.add('film $i');
      }
      final entries = c.read(searchHistoryProvider);
      expect(entries, hasLength(SearchHistoryNotifier.maxEntries));
      expect(entries.first, 'film 14');
    });

    test('ignore les saisies vides, retrait et effacement', () async {
      final c = await _container({
        SearchHistoryNotifier.storageKey: ['dune', 'alien'],
      });
      final history = c.read(searchHistoryProvider.notifier)..add('   ');
      expect(c.read(searchHistoryProvider), ['dune', 'alien']);

      history.remove('dune');
      expect(c.read(searchHistoryProvider), ['alien']);

      history.clear();
      expect(c.read(searchHistoryProvider), isEmpty);
    });
  });
}
