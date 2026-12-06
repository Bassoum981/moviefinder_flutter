import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../domain/movie.dart';
import 'movie_api.dart';

/// Point d'entrée des données films pour la couche présentation.
///
/// Valide les paramètres avec les mêmes règles que l'API, pour ne pas
/// consommer de requête (et de quota OMDb) sur une saisie invalide.
class MovieRepository {
  MovieRepository(this._api);

  final MovieApi _api;

  static const maxQueryLength = 100;
  static const minYear = 1874;
  static const maxYear = 2100;
  static const maxPage = 100;
  static final imdbIdPattern = RegExp(r'^tt\d{7,10}$');

  /// Caractères invisibles de mise en forme (marques de direction, espaces
  /// de largeur nulle, BOM) qu'insèrent certains claviers ou copier-coller.
  static final _invisibleChars = RegExp(
    '[\u00AD\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]',
  );

  /// Nettoie une saisie : caractères invisibles retirés, espaces normalisés.
  static String normalizeQuery(String query) => query
      .replaceAll(_invisibleChars, '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Recherche par titre. [query] est nettoyé des espaces superflus.
  Future<SearchResult> search(
    String query, {
    int? year,
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final q = normalizeQuery(query);
    if (q.isEmpty) {
      throw const InvalidRequestException('Saisissez un titre à rechercher.');
    }
    if (q.length > maxQueryLength) {
      throw const InvalidRequestException(
        'La recherche ne doit pas dépasser $maxQueryLength caractères.',
      );
    }
    if (year != null && (year < minYear || year > maxYear)) {
      throw const InvalidRequestException(
        'L\'année doit être comprise entre $minYear et $maxYear.',
      );
    }
    if (page < 1 || page > maxPage) {
      throw const InvalidRequestException(
        'La page doit être comprise entre 1 et $maxPage.',
      );
    }
    return _api.search(
      query: q,
      year: year,
      page: page,
      cancelToken: cancelToken,
    );
  }

  /// Détail d'un film par identifiant IMDb (`tt1375666`).
  Future<MovieDetail> getById(String id, {CancelToken? cancelToken}) async {
    if (!imdbIdPattern.hasMatch(id)) {
      throw InvalidRequestException(
        'Identifiant de film invalide.',
        detail: 'Identifiant IMDb mal formé : $id',
      );
    }
    return _api.getById(id, cancelToken: cancelToken);
  }
}

final movieRepositoryProvider = Provider<MovieRepository>(
  (ref) => MovieRepository(ref.watch(movieApiProvider)),
);
