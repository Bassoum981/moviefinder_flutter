import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';

/// Paramètres de connexion à l'API MovieFinder.
@immutable
class ApiConfig {
  const ApiConfig({required this.baseUrl, required this.apiKey});

  final String baseUrl;
  final String apiKey;

  /// La clé n'apparaît jamais dans les logs.
  @override
  String toString() => 'ApiConfig(baseUrl: $baseUrl, apiKey: ***)';
}

const apiKeyHeader = 'X-API-Key';

/// Crée le client HTTP. [adapter] permet d'injecter un faux transport en test.
Dio createDio(
  ApiConfig config, {
  HttpClientAdapter? adapter,
  bool enableLogging = kDebugMode,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      headers: {
        apiKeyHeader: config.apiKey,
        Headers.acceptHeader: Headers.jsonContentType,
      },
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  if (enableLogging) {
    // Méthode, URL et statut uniquement : jamais les headers (clé API).
    dio.interceptors.add(
      LogInterceptor(
        request: false,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
  return dio;
}

final apiConfigProvider = Provider<ApiConfig>(
  (ref) => const ApiConfig(baseUrl: Env.apiBaseUrl, apiKey: Env.apiKey),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio(ref.watch(apiConfigProvider));
  ref.onDispose(dio.close);
  return dio;
});
