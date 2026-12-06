import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../error/app_exception.dart';

/// Convertit une [DioException] en [AppException] typée.
///
/// Les réponses d'erreur de l'API suivent ProblemDetail (RFC 9457) : seul le
/// champ `detail` est exploité.
AppException mapDioException(DioException e) {
  return switch (e.type) {
    DioExceptionType.cancel => const RequestCancelledException(),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => NetworkException(detail: e.message),
    DioExceptionType.badResponse => _fromResponse(e.response),
    DioExceptionType.transformTimeout => UnexpectedException(detail: e.message),
    DioExceptionType.unknown =>
      e.error is SocketException || e.error is HttpException
          ? NetworkException(detail: e.error.toString())
          : UnexpectedException(detail: e.error?.toString() ?? e.message),
  };
}

AppException _fromResponse(Response<Object?>? response) {
  final status = response?.statusCode;
  final problem = _problemDetail(response?.data);
  final detail = problem?.detail;

  return switch (status) {
    400 => InvalidRequestException(
      detail ?? 'Requête invalide.',
      detail: detail,
      statusCode: 400,
    ),
    401 || 403 => UnauthorizedException(detail: detail, statusCode: status!),
    404 => NotFoundException(detail: detail),
    // L'API signale le quota OMDb par un 503 ProblemDetail ; un 503 sans corps
    // vient du reverse proxy (application arrêtée, redéploiement…).
    503 when problem != null => QuotaExceededException(detail: detail),
    502 ||
    503 ||
    504 => UpstreamUnavailableException(detail: detail, statusCode: status),
    _ => UnexpectedException(detail: detail, statusCode: status),
  };
}

typedef _Problem = ({String? title, String? detail});

/// Extrait un ProblemDetail, que le corps soit déjà décodé ou brut.
_Problem? _problemDetail(Object? data) {
  Object? body = data;
  if (body is String && body.isNotEmpty) {
    try {
      body = jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
  if (body is Map && body['status'] is int) {
    final title = body['title'];
    final detail = body['detail'];
    return (
      title: title is String ? title : null,
      detail: detail is String && detail.isNotEmpty ? detail : null,
    );
  }
  return null;
}
