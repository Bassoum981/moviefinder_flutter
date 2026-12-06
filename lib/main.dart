import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/env.dart';

void main() {
  try {
    Env.validate();
  } on StateError catch (e) {
    debugPrint(e.message);
    // Message détaillé en debug ; générique en release (pas d'info interne).
    runApp(
      ConfigErrorApp(
        message: kReleaseMode
            ? "L'application n'est pas correctement configurée."
            : e.message,
      ),
    );
    return;
  }
  runApp(
    ProviderScope(
      // Pas de relance automatique des providers en erreur : le quota OMDb est
      // partagé avec la production, l'utilisateur relance explicitement.
      retry: (_, _) => null,
      child: const MovieFinderApp(),
    ),
  );
}
