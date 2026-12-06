/// Erreurs applicatives typées, indépendantes de la couche HTTP.
///
/// [message] est destiné à l'utilisateur (français). [detail] reprend le
/// `detail` ProblemDetail renvoyé par l'API, pour le diagnostic.
sealed class AppException implements Exception {
  const AppException(this.message, {this.detail, this.statusCode});

  final String message;
  final String? detail;
  final int? statusCode;

  /// Vrai si relancer la même requête a une chance d'aboutir.
  bool get isRetryable => switch (this) {
    NetworkException() ||
    UpstreamUnavailableException() ||
    UnexpectedException() => true,
    InvalidRequestException() ||
    UnauthorizedException() ||
    NotFoundException() ||
    QuotaExceededException() ||
    RequestCancelledException() => false,
  };

  @override
  String toString() {
    final status = statusCode == null ? '' : ' [$statusCode]';
    final extra = detail == null ? '' : ' ($detail)';
    return '$runtimeType$status: $message$extra';
  }
}

/// Paramètre invalide (validation locale ou `400` de l'API).
final class InvalidRequestException extends AppException {
  const InvalidRequestException(
    super.message, {
    super.detail,
    super.statusCode,
  });
}

/// Clé API absente ou refusée (`401` / `403`).
final class UnauthorizedException extends AppException {
  const UnauthorizedException({super.detail, super.statusCode = 401})
    : super('Accès refusé par le serveur (clé API invalide).');
}

/// Ressource introuvable (`404`).
final class NotFoundException extends AppException {
  const NotFoundException({super.detail})
    : super('Film introuvable.', statusCode: 404);
}

/// Source de données (OMDb) ou serveur indisponible (`502`, `504`, `503` sans corps).
final class UpstreamUnavailableException extends AppException {
  const UpstreamUnavailableException({super.detail, super.statusCode})
    : super('Service momentanément indisponible. Réessayez plus tard.');
}

/// Quota journalier OMDb atteint (`503` avec ProblemDetail).
final class QuotaExceededException extends AppException {
  const QuotaExceededException({super.detail})
    : super(
        'Limite de recherches atteinte pour aujourd\'hui. Réessayez demain.',
        statusCode: 503,
      );
}

/// Pas de réseau, délai dépassé, erreur TLS.
final class NetworkException extends AppException {
  const NetworkException({super.detail})
    : super('Impossible de joindre le serveur. Vérifiez votre connexion.');
}

/// Requête annulée (nouvelle recherche, écran fermé). Ne pas afficher.
final class RequestCancelledException extends AppException {
  const RequestCancelledException() : super('Requête annulée.');
}

/// Réponse illisible ou erreur serveur non prévue.
final class UnexpectedException extends AppException {
  const UnexpectedException({super.detail, super.statusCode})
    : super('Une erreur inattendue est survenue.');
}
