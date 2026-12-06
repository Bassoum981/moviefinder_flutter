// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MovieSummary _$MovieSummaryFromJson(Map<String, dynamic> json) =>
    _MovieSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      year: (json['year'] as num?)?.toInt(),
      posterUrl: json['posterUrl'] as String?,
    );

Map<String, dynamic> _$MovieSummaryToJson(_MovieSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'year': instance.year,
      'posterUrl': instance.posterUrl,
    };

_MovieDetail _$MovieDetailFromJson(Map<String, dynamic> json) => _MovieDetail(
  id: json['id'] as String,
  title: json['title'] as String,
  year: (json['year'] as num?)?.toInt(),
  releaseDate: json['releaseDate'] == null
      ? null
      : DateTime.parse(json['releaseDate'] as String),
  rated: json['rated'] as String?,
  runtimeMinutes: (json['runtimeMinutes'] as num?)?.toInt(),
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  director: json['director'] as String?,
  actors:
      (json['actors'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  plot: json['plot'] as String?,
  posterUrl: json['posterUrl'] as String?,
  imdbRating: (json['imdbRating'] as num?)?.toDouble(),
);

Map<String, dynamic> _$MovieDetailToJson(_MovieDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'year': instance.year,
      'releaseDate': instance.releaseDate?.toIso8601String(),
      'rated': instance.rated,
      'runtimeMinutes': instance.runtimeMinutes,
      'genres': instance.genres,
      'director': instance.director,
      'actors': instance.actors,
      'plot': instance.plot,
      'posterUrl': instance.posterUrl,
      'imdbRating': instance.imdbRating,
    };

_SearchResult _$SearchResultFromJson(Map<String, dynamic> json) =>
    _SearchResult(
      page: (json['page'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      totalResults: (json['totalResults'] as num).toInt(),
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => MovieSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MovieSummary>[],
    );

Map<String, dynamic> _$SearchResultToJson(_SearchResult instance) =>
    <String, dynamic>{
      'page': instance.page,
      'totalPages': instance.totalPages,
      'totalResults': instance.totalResults,
      'results': instance.results.map((e) => e.toJson()).toList(),
    };
