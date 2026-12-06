import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_finder/core/error/app_exception.dart';
import 'package:movie_finder/core/network/api_client.dart';
import 'package:movie_finder/features/movies/data/movie_api.dart';

import '../../../helpers/fake_http_adapter.dart';

const _config = ApiConfig(baseUrl: 'http://api.test', apiKey: 'test-key');

const _inceptionJson = {
  'id': 'tt1375666',
  'title': 'Inception',
  'year': 2010,
  'releaseDate': '2010-07-16',
  'rated': 'PG-13',
  'runtimeMinutes': 148,
  'genres': ['Adventure', 'Sci-Fi', 'Thriller'],
  'director': 'Christopher Nolan',
  'actors': ['Leonardo DiCaprio', 'Joseph Gordon-Levitt', 'Elliot Page'],
  'plot': 'Dom Cobb is a skilled thief...',
  'posterUrl': 'https://m.media-amazon.com/images/x.jpg',
  'imdbRating': 8.8,
};

void main() {
  late FakeHttpAdapter adapter;
  late MovieApi api;

  void respond(FakeHandler handler) {
    adapter = FakeHttpAdapter(handler);
    api = MovieApi(createDio(_config, adapter: adapter, enableLogging: false));
  }

  group('search', () {
    test('envoie la clé API et les paramètres, puis parse la page', () async {
      respond(
        (_) => FakeHttpAdapter.json({
          'page': 1,
          'totalPages': 2,
          'totalResults': 12,
          'results': [
            {
              'id': 'tt1375666',
              'title': 'Inception',
              'year': 2010,
              'posterUrl': null,
            },
          ],
        }),
      );

      final result = await api.search(query: 'inception', year: 2010);

      final request = adapter.requests.single;
      expect(request.path, '/api/movies/search');
      expect(request.headers[apiKeyHeader], 'test-key');
      expect(request.queryParameters, {
        'q': 'inception',
        'year': 2010,
        'page': 1,
      });
      expect(result.totalResults, 12);
      expect(result.hasMore, isTrue);
      expect(result.results.single.title, 'Inception');
      expect(result.results.single.posterUrl, isNull);
    });

    test("n'envoie pas l'année quand elle est absente", () async {
      respond(
        (_) => FakeHttpAdapter.json({
          'page': 1,
          'totalPages': 0,
          'totalResults': 0,
          'results': <Object>[],
        }),
      );

      final result = await api.search(query: 'zzz');

      expect(
        adapter.requests.single.queryParameters.containsKey('year'),
        false,
      );
      expect(result.results, isEmpty);
      expect(result.hasMore, isFalse);
    });
  });

  group('getById', () {
    test('parse le détail complet', () async {
      respond((_) => FakeHttpAdapter.json(_inceptionJson));

      final movie = await api.getById('tt1375666');

      expect(adapter.requests.single.path, '/api/movies/tt1375666');
      expect(movie.releaseDate, DateTime(2010, 7, 16));
      expect(movie.runtimeMinutes, 148);
      expect(movie.genres, hasLength(3));
      expect(movie.imdbRating, 8.8);
    });

    test('accepte les champs absents (null, listes vides)', () async {
      respond(
        (_) => FakeHttpAdapter.json({
          'id': 'tt0000001',
          'title': 'Inconnu',
          'genres': null,
          'imdbRating': 7,
        }),
      );

      final movie = await api.getById('tt0000001');

      expect(movie.year, isNull);
      expect(movie.releaseDate, isNull);
      expect(movie.genres, isEmpty);
      expect(movie.actors, isEmpty);
      expect(movie.imdbRating, 7.0);
    });
  });

  group('erreurs', () {
    Future<Object?> errorOf(FakeHandler handler) async {
      respond(handler);
      try {
        await api.getById('tt1375666');
      } catch (e) {
        return e;
      }
      fail('Une exception était attendue');
    }

    test(
      '400 ProblemDetail → InvalidRequestException avec le detail',
      () async {
        final e = await errorOf(
          (_) => FakeHttpAdapter.problem(400, 'Too many results.'),
        );
        expect(e, isA<InvalidRequestException>());
        expect((e! as AppException).message, 'Too many results.');
      },
    );

    test('401 → UnauthorizedException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.problem(401, 'Clé API invalide'),
      );
      expect(e, isA<UnauthorizedException>());
    });

    test('404 → NotFoundException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.problem(404, 'Film introuvable : tt1375666'),
      );
      expect(e, isA<NotFoundException>());
      expect((e! as AppException).detail, 'Film introuvable : tt1375666');
    });

    test('502 → UpstreamUnavailableException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.problem(502, 'OMDb indisponible'),
      );
      expect(e, isA<UpstreamUnavailableException>());
    });

    test('503 ProblemDetail → QuotaExceededException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.problem(503, 'Quota OMDb atteint'),
      );
      expect(e, isA<QuotaExceededException>());
    });

    test(
      '503 sans ProblemDetail (proxy) → UpstreamUnavailableException',
      () async {
        final e = await errorOf(
          (_) => FakeHttpAdapter.raw('no available server', status: 503),
        );
        expect(e, isA<UpstreamUnavailableException>());
      },
    );

    test('500 → UnexpectedException', () async {
      final e = await errorOf((_) => FakeHttpAdapter.raw('', status: 500));
      expect(e, isA<UnexpectedException>());
      expect((e! as AppException).statusCode, 500);
    });

    test('erreur de connexion → NetworkException', () async {
      final e = await errorOf(
        (options) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'Connection refused',
        ),
      );
      expect(e, isA<NetworkException>());
    });

    test('délai dépassé → NetworkException', () async {
      final e = await errorOf(
        (options) => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        ),
      );
      expect(e, isA<NetworkException>());
    });

    test('annulation → RequestCancelledException', () async {
      final e = await errorOf(
        (options) => throw DioException.requestCancelled(
          requestOptions: options,
          reason: 'nouvelle recherche',
        ),
      );
      expect(e, isA<RequestCancelledException>());
    });

    test('corps non JSON → UnexpectedException', () async {
      final e = await errorOf((_) => FakeHttpAdapter.raw('<html>'));
      expect(e, isA<UnexpectedException>());
    });

    test('JSON de forme inattendue → UnexpectedException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.json({'id': 42, 'title': null}),
      );
      expect(e, isA<UnexpectedException>());
    });

    test('date mal formée → UnexpectedException', () async {
      final e = await errorOf(
        (_) => FakeHttpAdapter.json({..._inceptionJson, 'releaseDate': 'N/A'}),
      );
      expect(e, isA<UnexpectedException>());
    });
  });

  test("ApiConfig ne révèle pas la clé dans toString", () {
    expect(_config.toString(), isNot(contains('test-key')));
  });
}
