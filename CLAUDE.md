# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projet

Client Flutter (iOS / Android) de l'API REST **MovieFinder** (backend Spring Boot séparé, hors de ce dépôt). Le contrat de l'API est décrit dans `ApiReadme.md` : c'est la référence pour les modèles, les routes et la gestion d'erreurs côté client.

### Décisions actées
- Identifiant d'app : **`tech.bassoum.moviefinder`** (Android `applicationId`/`namespace`, iOS `PRODUCT_BUNDLE_IDENTIFIER`). Ne plus le changer après publication.
- Cibles : **iOS et Android uniquement** (les dossiers desktop/web générés ne sont pas maintenus).
- Gestion d'état : **Riverpod** (`flutter_riverpod`, sans codegen), navigation `go_router`, HTTP `dio`, modèles `freezed` + `json_serializable`, favoris locaux via `shared_preferences` (inclus dans la v1).
- Clé API : intégrée au binaire via `--dart-define` (risque accepté : usage personnel, clé client dédiée et révocable). Ne jamais la logger.

### Feuille de route
0. Fondations ✅ · 1. Couche data ✅ · 2. Recherche ✅ · 3. Détail ✅ · 4. Favoris + historique ✅ · 5. Qualité et livraison ✅ (pas de flavors : un seul backend).

## Architecture

Organisation par fonctionnalité : `lib/core/` (config, thème, router, réseau, erreurs) et `lib/features/<feature>/{data,domain,presentation}`. `main.dart` appelle `Env.validate()` (échec explicite si la config manque) puis monte `ProviderScope` → `MovieFinderApp` (`lib/app.dart`, `MaterialApp.router`). Le `GoRouter` est exposé par `appRouterProvider` (`lib/core/router/app_router.dart`). Thème **sombre uniquement**, palette tirée de l'icône (`assets/icone.PNG`) : constantes `AppColors` dans `lib/core/theme/app_theme.dart` (fond `#0B0B0E`, partagé avec le splash et le fond d'icône adaptative Android). Toute nouvelle couleur passe par `AppColors`. Les déclinaisons d'icône sont dans `assets/icon/` (`app_icon.png` sans transparence pour iOS, `app_icon_foreground.png` pour l'icône adaptative et le splash Android 12, `splash_logo.png`).

Flux de données : `dioProvider` (`lib/core/network/api_client.dart`, header `X-API-Key` posé dans `BaseOptions`, logs sans headers) → `MovieApi` (HTTP + parsing, ne lève que des `AppException`) → `MovieRepository` (valide les paramètres avec les mêmes bornes que l'API pour ne pas consommer de quota OMDb) → providers de présentation.
- Erreurs : `lib/core/error/app_exception.dart` (sealed, `message` affichable en français, `detail` = ProblemDetail serveur). Conversion dans `lib/core/network/api_error_mapper.dart` ; règle notable : `503` **avec** corps ProblemDetail = quota OMDb, `503` sans corps = proxy/app indisponible. `RequestCancelledException` ne doit jamais être affichée.
- Modèles `freezed` dans `lib/features/movies/domain/movie.dart`, avec `fromJson` directement (le JSON de l'API correspond au domaine, pas de couche DTO séparée). Fichiers `*.freezed.dart` / `*.g.dart` générés : relancer `build_runner` après toute modification.
- Recherche : `MovieSearchNotifier` (`lib/features/movies/presentation/search/`) porte toute la logique (debounce 500 ms, recherche auto à partir de 3 caractères, sans minimum sur validation clavier, annulation via `CancelToken` + compteur de génération contre les réponses obsolètes, cache LRU mémoire de 30 pages, dédoublonnage par id entre pages). L'écran ne fait que lire `SearchState` (pattern matching sur ses champs) ; la page suivante est déclenchée par la construction du pied de liste (`_LoadMoreTrigger`).
- Détail : route `/movie/:id` (`AppRoutes.movieDetail(id)`, `MovieSummary` passé en `extra` pour un affichage immédiat). `movieDetailProvider` (`FutureProvider.autoDispose.family`) annule la requête à la fermeture et garde la fiche 10 min (`keepAlive` + timer). Transition Hero de l'affiche via `posterHeroTag(id)` : tout nouvel écran affichant une affiche de film doit réutiliser ce tag, et une même liste ne doit jamais contenir deux fois le même id.
- Navigation : `StatefulShellRoute.indexedStack` (`lib/core/router/app_router.dart` + `app_shell.dart`), onglets Recherche (`/`) et Favoris (`/favorites`), chacun avec sa pile ; le détail existe dans les deux branches (`AppRoutes.movieDetail(id, base: …)`).
- Stockage local : `SharedPreferences` chargé dans `main()` puis injecté via `sharedPreferencesProvider` (`lib/core/storage/`). Favoris = JSON de `MovieSummary` (`favorites.v1`, `lib/features/favorites/`), historique = 10 chaînes max (`search_history.v1`). Changer le format ⇒ nouvelle clé versionnée. L'historique n'enregistre que les recherches volontaires (validation clavier, ouverture d'un résultat), jamais les saisies du debounce.
- Tests widget : partir de `testOverrides(...)` (`test/helpers/test_overrides.dart`), qui fournit stockage en mémoire, traducteur factice et repository mocké.
- **Relance automatique Riverpod désactivée** (`retry: (_, _) => null` sur `ProviderScope` dans `main.dart` et sur `movieDetailProvider`) pour protéger le quota OMDb ; les relances passent par `ref.invalidate` sur action utilisateur.
- **Données en français** (OMDb ne renvoie que de l'anglais) : genres et classification traduits par dictionnaire (`lib/core/i18n/movie_labels.dart`) ; synopsis traduit **sur l'appareil** par Google ML Kit (`lib/core/translation/translator.dart`, interface `TextTranslator`, `translationProvider`), modèle FR ≈ 30 Mo téléchargé à la première traduction. L'original reste affiché pendant la traduction et en cas d'échec ; mention « Traduit automatiquement par Google » obligatoire (conditions ML Kit). Titres et recherche restent en anglais. En test, surcharger `translatorProvider` avec `FakeTranslator` (`test/helpers/`).
- **Config native iOS ML Kit (SwiftPM)** : `OTHER_LDFLAGS = -ObjC -all_load` sur la cible Runner et `ios/Runner/MLKitTranslate_resource.bundle` (release `d-date/google-mlkit-swiftpm` 9.0.3) dans Copy Bundle Resources. À refaire si le projet iOS est régénéré ou si la version du plugin change.
- Page À propos (`lib/features/about/`, route `/about` dans l'onglet Recherche). Version lue via `AppInfo` (`lib/core/config/app_info.dart`) depuis les defines `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` injectés par l'outil Flutter : pas de plugin `package_info_plus`.
- Formats d'affichage français (durée, date, note) : `lib/core/utils/formatters.dart`, sans `intl`.
- `AppException.isRetryable` décide de l'affichage du bouton « Réessayer » ; `MessageView.error` (`lib/core/widgets/`) est la vue d'erreur partagée.
- Tests HTTP : `test/helpers/fake_http_adapter.dart` (faux `HttpClientAdapter` injecté via `createDio(..., adapter:, enableLogging: false)`), jamais d'appel réseau réel. Repository testé avec `mocktail`. Notifier et écrans : `MockMovieRepository` et fixtures dans `test/helpers/movie_fixtures.dart`, injectés via `movieRepositoryProvider.overrideWithValue` (pas d'URL d'affiche dans les fixtures : `CachedNetworkImage` ne fonctionne pas en test widget).

## Livraison

- CI : `.github/workflows/ci.yml` (code généré à jour, `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`), sans secret. Le code généré (`*.freezed.dart`, `*.g.dart`) est versionné : relancer `build_runner` avant de committer une modification de modèle.
- Signature Android : `android/key.properties` (ignoré, modèle `android/key.properties.example`) lu par `android/app/build.gradle.kts` ; absent ⇒ release signée avec la clé debug. Vérifier avec `cd android && ./gradlew -q :app:signingReport`.
- Accessibilité : `test/accessibility_test.dart` applique les règles Flutter (cibles tactiles 48 px, libellés, contraste) et un texte à 200 %. Tout nouvel écran doit y être ajouté. Les lignes de liste exposent un libellé unique (`MovieListTile`), les boutons icônes un `semanticLabel` qui nomme le film.

## Git

Committer chaque changement (une étape ou correction = un commit), message en français, **auteur = identité Git de l'utilisateur, sans trailer `Co-Authored-By` ni mention de Claude**. Vérifier qu'aucun secret (`.env`) n'est indexé. Ne pas pousser sans demande.

## Commandes

```bash
flutter pub get                       # dépendances
flutter run --dart-define-from-file=.env   # lancer (config obligatoire)
dart run build_runner build -d        # régénérer freezed / json_serializable
dart run flutter_launcher_icons       # régénérer les icônes (config dans pubspec.yaml)
dart run flutter_native_splash:create # régénérer l'écran de démarrage natif
flutter analyze                       # lint (flutter_lints, voir analysis_options.yaml)
dart format lib test                  # formatage
flutter test                          # tous les tests
flutter test test/widget_test.dart    # un fichier
flutter test --plain-name "démarre"   # un test par nom
```

## Particularités du code

- **Material via le package `material_ui`** : importer `package:material_ui/material_ui.dart`, pas `package:flutter/material.dart` (dépendance `material_ui` dans `pubspec.yaml`).
- SDK Dart `^3.14` : le code utilise les *dot shorthands* (`.fromSeed(...)`, `.center`) ; rester cohérent avec ce style.
- Config : fichier `.env` à la racine (ignoré par Git ; modèle versionné : `.env.example`) avec `API_BASE_URL` et `API_KEY`, lus via `Env` (`lib/core/config/env.dart`). Si la config est invalide, `main.dart` affiche `ConfigErrorApp` (message détaillé en debug seulement). La config de lancement IntelliJ (`.idea/runConfigurations/main_dart.xml`) passe déjà `--dart-define-from-file=.env`. Les tests widget n'appellent pas `Env.validate()`.
- **Les tests manuels se font contre le backend en ligne (production, HTTPS)**, pas en local : `Env.validate()` exige `https://`, aucune exception HTTP en clair n'est configurée. Le quota OMDb (1 000 req/jour) est donc partagé avec la prod : limiter les appels (debounce, cache mémoire, validation locale) et **ne jamais faire appeler le vrai backend par `flutter test`**.
- `analysis_options.yaml` exclut les dossiers de plateformes (`android/`, `ios/`, `web/`, etc.) de l'analyse.

## Contrat de l'API backend (résumé de `ApiReadme.md`)

- Toutes les routes `/api/**` exigent le header `X-API-Key`.
- `GET /api/movies/search?q=&year=&page=` → `{ page, totalPages, totalResults, results: [{ id, title, year, posterUrl }] }`. 10 résultats/page, `q` 1–100 caractères, `page` 1–100. Aucun résultat = `200` avec liste vide.
- `GET /api/movies/{id}` (`id` IMDb : `tt` + 7 à 10 chiffres) → détail (`releaseDate`, `rated`, `runtimeMinutes`, `genres[]`, `director`, `actors[]`, `plot`, `posterUrl`, `imdbRating`). Les champs absents valent `null` ou liste vide : les modèles Dart doivent être nullables en conséquence.
- Erreurs au format ProblemDetail (RFC 9457 : `type`, `title`, `status`, `detail`). Codes à gérer : `400`, `401`, `404`, `502` (OMDb indisponible), `503` (quota OMDb journalier atteint).
