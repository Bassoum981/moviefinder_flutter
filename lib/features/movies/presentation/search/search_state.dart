import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/app_exception.dart';
import '../../data/movie_repository.dart';
import '../../domain/movie.dart';

part 'search_state.freezed.dart';

/// État de l'écran de recherche.
///
/// [query] est la recherche effectivement lancée (pas forcément le texte en
/// cours de saisie). `query.isEmpty` = aucune recherche.
@freezed
abstract class SearchState with _$SearchState {
  const SearchState._();

  const factory SearchState({
    @Default('') String query,
    int? year,
    @Default(<MovieSummary>[]) List<MovieSummary> movies,

    /// Dernière page chargée (0 = aucune).
    @Default(0) int page,
    @Default(0) int totalPages,
    @Default(0) int totalResults,

    /// Chargement de la première page.
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,

    /// Échec de la première page.
    AppException? error,

    /// Échec d'une page suivante (les résultats déjà chargés restent visibles).
    AppException? loadMoreError,
  }) = _SearchState;

  bool get hasMore => page < totalPages && page < MovieRepository.maxPage;
}
