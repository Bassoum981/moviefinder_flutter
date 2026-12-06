/// Configuration injectée au build via `--dart-define-from-file=.env`.
///
/// Aucune valeur par défaut : l'application refuse de démarrer si la
/// configuration est absente ou invalide (voir [Env.validate]).
abstract final class Env {
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String apiKey = String.fromEnvironment('API_KEY');

  /// Lève une [StateError] explicite si la configuration est incomplète.
  static void validate() {
    final errors = <String>[];

    final uri = Uri.tryParse(apiBaseUrl);
    if (apiBaseUrl.isEmpty) {
      errors.add('API_BASE_URL manquant');
    } else if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      // Backend en ligne uniquement : HTTPS obligatoire.
      errors.add('API_BASE_URL doit être une URL https:// : "$apiBaseUrl"');
    }

    if (apiKey.isEmpty) {
      errors.add('API_KEY manquant');
    }

    if (errors.isNotEmpty) {
      throw StateError(
        'Configuration invalide (${errors.join(', ')}). '
        'Lancer avec --dart-define-from-file=.env '
        '(voir .env.example).',
      );
    }
  }
}
