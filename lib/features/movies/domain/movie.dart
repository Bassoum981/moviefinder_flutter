import 'package:freezed_annotation/freezed_annotation.dart';

part 'movie.freezed.dart';
part 'movie.g.dart';

/// Film dans une liste de résultats (et dans les favoris).
@freezed
abstract class MovieSummary with _$MovieSummary {
  const factory MovieSummary({
    required String id,
    required String title,
    int? year,
    String? posterUrl,
  }) = _MovieSummary;

  factory MovieSummary.fromJson(Map<String, dynamic> json) =>
      _$MovieSummaryFromJson(json);
}

/// Détail complet d'un film. Les valeurs absentes chez OMDb valent `null`
/// (ou liste vide).
@freezed
abstract class MovieDetail with _$MovieDetail {
  const MovieDetail._();

  const factory MovieDetail({
    required String id,
    required String title,
    int? year,
    DateTime? releaseDate,
    String? rated,
    int? runtimeMinutes,
    @Default(<String>[]) List<String> genres,
    String? director,
    @Default(<String>[]) List<String> actors,
    String? plot,
    String? posterUrl,
    double? imdbRating,
  }) = _MovieDetail;

  factory MovieDetail.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailFromJson(json);

  MovieSummary toSummary() =>
      MovieSummary(id: id, title: title, year: year, posterUrl: posterUrl);
}

/// Page de résultats de recherche (10 films par page).
@freezed
abstract class SearchResult with _$SearchResult {
  const SearchResult._();

  const factory SearchResult({
    required int page,
    required int totalPages,
    required int totalResults,
    @Default(<MovieSummary>[]) List<MovieSummary> results,
  }) = _SearchResult;

  factory SearchResult.fromJson(Map<String, dynamic> json) =>
      _$SearchResultFromJson(json);

  bool get hasMore => page < totalPages;
}
