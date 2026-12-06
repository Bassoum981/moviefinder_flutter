import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_mapper.dart';
import '../domain/movie.dart';

/// Accès HTTP brut aux routes `/api/movies`. Ne valide pas les paramètres
/// (voir `MovieRepository`) ; ne lève que des [AppException].
class MovieApi {
  MovieApi(this._dio);

  final Dio _dio;

  Future<SearchResult> search({
    required String query,
    int? year,
    int page = 1,
    CancelToken? cancelToken,
  }) {
    return _get(
      '/api/movies/search',
      queryParameters: {'q': query, 'year': ?year, 'page': page},
      parse: SearchResult.fromJson,
      cancelToken: cancelToken,
    );
  }

  Future<MovieDetail> getById(String id, {CancelToken? cancelToken}) {
    return _get(
      '/api/movies/${Uri.encodeComponent(id)}',
      parse: MovieDetail.fromJson,
      cancelToken: cancelToken,
    );
  }

  Future<T> _get<T>(
    String path, {
    Map<String, Object>? queryParameters,
    required T Function(Map<String, dynamic> json) parse,
    CancelToken? cancelToken,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      Error.throwWithStackTrace(mapDioException(e), e.stackTrace);
    }

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw UnexpectedException(
        detail: 'Corps de réponse inattendu (${data.runtimeType})',
        statusCode: response.statusCode,
      );
    }
    try {
      return parse(data);
    } on TypeError catch (e, st) {
      Error.throwWithStackTrace(
        UnexpectedException(detail: 'Réponse illisible : $e'),
        st,
      );
    } on FormatException catch (e, st) {
      Error.throwWithStackTrace(
        UnexpectedException(detail: 'Réponse illisible : ${e.message}'),
        st,
      );
    }
  }
}

final movieApiProvider = Provider<MovieApi>(
  (ref) => MovieApi(ref.watch(dioProvider)),
);
