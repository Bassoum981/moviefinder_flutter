import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/preferences.dart';

/// Recherches récentes (la plus récente en premier), stockées sur l'appareil.
///
/// N'enregistrer que des recherches volontaires (validation clavier, ouverture
/// d'un résultat), pas les saisies intermédiaires du debounce.
class SearchHistoryNotifier extends Notifier<List<String>> {
  static const storageKey = 'search_history.v1';
  static const maxEntries = 10;

  @override
  List<String> build() => List.unmodifiable(
    ref.watch(sharedPreferencesProvider).getStringList(storageKey) ??
        const <String>[],
  );

  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    final lower = q.toLowerCase();
    _save(
      [
        q,
        ...state.where((e) => e.toLowerCase() != lower),
      ].take(maxEntries).toList(),
    );
  }

  void remove(String query) => _save(state.where((e) => e != query).toList());

  void clear() => _save(const []);

  void _save(List<String> entries) {
    state = List.unmodifiable(entries);
    ref.read(sharedPreferencesProvider).setStringList(storageKey, entries);
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );
