<p align="center">
  <img src="assets/icon/app_icon.png" alt="Icône MovieFinder" width="96" height="96">
</p>

<h1 align="center">MovieFinder</h1>

<p align="center">
  Recherche de films pour iOS et Android : titres, fiches détaillées, favoris hors ligne.<br>
  Client Flutter de l'API <a href="ApiReadme.md">MovieFinder</a> (Spring Boot, données OMDb).
</p>

## Captures

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-accueil.png" width="200" alt="Accueil avec recherches récentes"><br><sub>Accueil et recherches récentes</sub></td>
    <td align="center"><img src="docs/screenshots/02-resultats.png" width="200" alt="Résultats de recherche"><br><sub>Résultats</sub></td>
    <td align="center"><img src="docs/screenshots/03-detail.png" width="200" alt="Fiche détaillée d'un film"><br><sub>Fiche du film</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-filtre-annee.png" width="200" alt="Filtre par année de sortie"><br><sub>Filtre par année</sub></td>
    <td align="center"><img src="docs/screenshots/05-favoris.png" width="200" alt="Liste des favoris"><br><sub>Favoris</sub></td>
    <td align="center"><img src="docs/screenshots/06-a-propos.png" width="200" alt="Page À propos"><br><sub>À propos</sub></td>
  </tr>
</table>

## Fonctionnalités

- **Recherche par titre** avec filtre d'année et chargement progressif des pages. La recherche part seule après une courte pause (3 caractères minimum), ou immédiatement avec la touche « Rechercher ».
- **Fiche détaillée** : affiche, note IMDb, durée, classification, genres, synopsis, réalisation, distribution, date de sortie.
- **En français** : genres et classification traduits ; synopsis traduit **sur l'appareil** par Google ML Kit (hors ligne après le premier téléchargement du modèle), avec accès au texte original.
- **Favoris** stockés sur l'appareil, consultables hors connexion ; glisser pour retirer, avec annulation.
- **Historique** des 10 dernières recherches.
- **Sobre en requêtes** : debounce, annulation des requêtes obsolètes, cache mémoire des pages et des fiches, aucune relance automatique (le quota OMDb est de 1 000 requêtes par jour).
- **Accessibilité** : libellés pour lecteur d'écran, cibles tactiles de 48 px, texte agrandi jusqu'à 200 %, vérifiés par des tests.
- **Page À propos** : version, sources des données, confidentialité, licences open source.
- Thème sombre unique, aligné sur l'icône.

## Stack

| | |
|---|---|
| Framework | Flutter 3.50 · Dart 3.14 (`material_ui`) |
| État | Riverpod 3 |
| Navigation | go_router (onglets avec `StatefulShellRoute`) |
| Réseau | dio |
| Modèles | freezed + json_serializable |
| Stockage local | shared_preferences |
| Traduction | google_mlkit_translation (sur l'appareil) |
| Tests | flutter_test, mocktail, integration_test |

## Démarrage

### Prérequis

- Flutter 3.50 (stable) et Xcode 15.3+ (iOS) ou Android Studio (Android)
- Une instance de l'[API MovieFinder](ApiReadme.md) accessible en **HTTPS** et une clé client

### Configuration

```bash
cp .env.example .env
```

```dotenv
API_BASE_URL=https://votre-backend.exemple.com
API_KEY=votre-cle-client
```

`.env` est ignoré par Git. Les valeurs sont injectées **à la compilation** (`--dart-define-from-file`) : après modification, relancer complètement l'application. Si la configuration est absente ou invalide, l'application affiche un écran « Configuration manquante » qui indique la variable en cause.

> La clé API est embarquée dans l'application et peut en être extraite : utilisez une clé client dédiée, révocable côté backend.

### Lancer

```bash
flutter pub get
flutter run --dart-define-from-file=.env
```

Sous IntelliJ / Android Studio, la configuration de lancement `main.dart` passe déjà `--dart-define-from-file=.env`.

> **iOS** : le premier build télécharge les dépendances ML Kit (environ 340 Mo via Swift Package Manager). Les builds suivants réutilisent ce cache : évitez `flutter clean`.

## Architecture

```
lib/
├── core/                 # transversal
│   ├── config/           # lecture et validation du .env
│   ├── error/            # AppException (hiérarchie scellée, messages en français)
│   ├── network/          # client dio, conversion des erreurs ProblemDetail
│   ├── router/           # go_router, coque à onglets
│   ├── storage/          # SharedPreferences injecté
│   ├── translation/      # traduction ML Kit
│   ├── i18n/ utils/      # libellés et formats français
│   ├── theme/ widgets/   # thème sombre, vues partagées
└── features/
    ├── movies/
    │   ├── data/         # MovieApi (HTTP) → MovieRepository (validation)
    │   ├── domain/       # modèles freezed
    │   └── presentation/ # recherche, détail, historique
    └── favorites/        # favoris (état, écran, bouton)
```

Flux de données : `dio` → `MovieApi` (HTTP et parsing, ne lève que des `AppException`) → `MovieRepository` (mêmes règles de validation que l'API, pour ne pas consommer de quota sur une saisie invalide) → providers Riverpod → écrans.

Les détails d'implémentation et les conventions du projet sont dans [CLAUDE.md](CLAUDE.md) ; le contrat de l'API dans [ApiReadme.md](ApiReadme.md).

## Tests et qualité

```bash
flutter analyze
dart format lib test
flutter test                               # unitaires, widgets, accessibilité
dart run build_runner build -d             # après modification d'un modèle
```

Les tests n'appellent jamais le backend : HTTP, stockage et traduction sont simulés.
La CI GitHub Actions (`.github/workflows/ci.yml`) vérifie à chaque push et pull request le code généré, le formatage, l'analyse statique et les tests.

### Régénérer les captures

Sur un simulateur iOS démarré (contre le backend du `.env` : une recherche et une fiche) :

```bash
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshots_test.dart \
  --dart-define-from-file=.env -d <id-du-simulateur>
xcrun simctl status_bar booted clear
```

Les images sont écrites dans `docs/screenshots/`.

## Publication

- **Identifiant d'application** : `tech.bassoum.moviefinder` (iOS et Android).
- **Android** : créer une clé d'envoi hors du dépôt, puis renseigner `android/key.properties` à partir de `android/key.properties.example` :

  ```bash
  keytool -genkey -v -keystore ~/keys/moviefinder-upload.jks \
    -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  flutter build appbundle --dart-define-from-file=.env
  ```

  Sans `key.properties`, la release est signée avec la clé de debug.
- **iOS** : choisir l'équipe de signature dans Xcode (Runner → Signing & Capabilities), puis `flutter build ipa --dart-define-from-file=.env`.
- **Icône et écran de démarrage** : sources dans `assets/icon/`, régénération avec `dart run flutter_launcher_icons` et `dart run flutter_native_splash:create`.

## Crédits

Données de films : [OMDb API](https://www.omdbapi.com). Traduction automatique : Google ML Kit.
