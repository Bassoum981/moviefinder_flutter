import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/preferences.dart';
import '../movies/domain/movie.dart';

/// Films favoris, stockés sur l'appareil (le plus récent en premier).
class FavoritesNotifier extends Notifier<List<MovieSummary>> {
  static const storageKey = 'favorites.v1';

  @override
  List<MovieSummary> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return List.unmodifiable(
        list.map((e) => MovieSummary.fromJson(e as Map<String, dynamic>)),
      );
    } on Object catch (e) {
      // Données corrompues ou ancien format : on repart d'une liste vide
      // plutôt que de bloquer l'application.
      debugPrint('[Favorites] lecture impossible, réinitialisation : $e');
      return const [];
    }
  }

  bool isFavorite(String id) => state.any((m) => m.id == id);

  void toggle(MovieSummary movie) =>
      isFavorite(movie.id) ? remove(movie.id) : add(movie);

  void add(MovieSummary movie, {int index = 0}) {
    if (isFavorite(movie.id)) return;
    final next = [...state]..insert(index.clamp(0, state.length), movie);
    _save(next);
  }

  void remove(String id) {
    _save(state.where((m) => m.id != id).toList());
  }

  void _save(List<MovieSummary> movies) {
    state = List.unmodifiable(movies);
    ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode([for (final m in movies) m.toJson()]),
        );
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<MovieSummary>>(
      FavoritesNotifier.new,
    );

/// Vrai si le film est en favori ; ne reconstruit que si ce statut change.
final isFavoriteProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(
    favoritesProvider.select((list) => list.any((m) => m.id == id)),
  ),
);
