<p align="center">
  <img src="assets/icon/app_icon.png" alt="Icône MovieFinder" width="112" height="112">
</p>

<h1 align="center">MovieFinder</h1>

<p align="center">
  Recherchez des films, consultez leur fiche en français et gardez vos favoris hors connexion.
</p>

<p align="center">
  <a href="https://github.com/Bassoum981/moviefinder_flutter/actions/workflows/ci.yml"><img src="https://github.com/Bassoum981/moviefinder_flutter/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50">
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white" alt="Dart 3.14">
  <img src="https://img.shields.io/badge/plateformes-Android%20%7C%20iOS-555" alt="Android | iOS">
</p>

<!-- TODO : remplacer l'URL ci-dessous par le lien de téléchargement de l'APK sur le portfolio. -->
<p align="center">
  <a href="https://VOTRE-PORTFOLIO.exemple/moviefinder/MovieFinder-1.0.0.apk">
    <img src="https://img.shields.io/badge/T%C3%A9l%C3%A9charger-APK%20Android%201.0.0-111?style=for-the-badge&logo=android&logoColor=3DDC84" alt="Télécharger l'APK Android">
  </a>
</p>

---

## Sommaire

- [Aperçu](#aperçu)
- [Télécharger](#télécharger)
- [Fonctionnalités](#fonctionnalités)
- [Stack technique](#stack-technique)
- [Démarrage](#démarrage)
- [Architecture](#architecture)
- [Tests et qualité](#tests-et-qualité)
- [Compiler et publier](#compiler-et-publier)
- [Crédits](#crédits)

## Aperçu

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-accueil.png" width="200" alt="Accueil avec recherches récentes"><br><sub>Accueil</sub></td>
    <td align="center"><img src="docs/screenshots/02-resultats.png" width="200" alt="Résultats de recherche"><br><sub>Résultats</sub></td>
    <td align="center"><img src="docs/screenshots/03-detail.png" width="200" alt="Fiche détaillée d'un film"><br><sub>Fiche du film</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-filtre-annee.png" width="200" alt="Filtre par année de sortie"><br><sub>Filtre par année</sub></td>
    <td align="center"><img src="docs/screenshots/05-favoris.png" width="200" alt="Liste des favoris"><br><sub>Favoris</sub></td>
    <td align="center"><img src="docs/screenshots/06-a-propos.png" width="200" alt="Page À propos"><br><sub>À propos</sub></td>
  </tr>
</table>

## Télécharger

| Plateforme | Version minimale | Installation |
|---|---|---|
| **Android** | Android 7.0 | [Télécharger l'APK](https://VOTRE-PORTFOLIO.exemple/moviefinder/MovieFinder-1.0.0.apk) (≈ 100 Mo), puis autoriser l'installation depuis des sources inconnues |
| **iOS** | iOS 15 | Pas de distribution publique : compiler depuis les sources ([Démarrage](#démarrage)) |

## Fonctionnalités

- **Recherche par titre**, filtre par année et chargement progressif des résultats. La recherche part seule après une courte pause (3 caractères minimum), ou immédiatement avec la touche « Rechercher ».
- **Fiche détaillée** : affiche, note IMDb, durée, classification, genres, synopsis, réalisation, distribution, date de sortie.
- **En français** : genres et classification traduits, synopsis traduit **sur l'appareil** par Google ML Kit (hors ligne après le premier téléchargement du modèle), texte original accessible.
- **Favoris** stockés sur l'appareil et consultables hors connexion ; glisser pour retirer, avec annulation.
- **Historique** des 10 dernières recherches.
- **Économe en requêtes** : debounce, annulation des requêtes obsolètes, cache mémoire, aucune relance automatique (quota OMDb de 1 000 requêtes par jour).
- **Accessible** : libellés pour lecteur d'écran, cibles tactiles de 48 px, texte agrandi jusqu'à 200 %, le tout vérifié par des tests.
- **Page À propos** : version, sources des données, confidentialité, licences open source.
- **Thème sombre** unique, dérivé de l'icône.

## Stack technique

| Domaine | Choix |
|---|---|
| Framework | Flutter 3.50 · Dart 3.14 (`material_ui`) |
| État | Riverpod 3 |
| Navigation | go_router (onglets via `StatefulShellRoute`) |
| Réseau | dio |
| Modèles | freezed + json_serializable |
| Stockage local | shared_preferences |
| Traduction | google_mlkit_translation (sur l'appareil) |
| Tests | flutter_test, mocktail, integration_test |
| CI | GitHub Actions |

L'application est le client de l'API **MovieFinder** (Spring Boot, données OMDb), hébergée dans un dépôt séparé. Son contrat est décrit dans [ApiReadme.md](ApiReadme.md).

## Démarrage

### Prérequis

- Flutter 3.50 (stable)
- Xcode 15.3+ pour iOS, Android Studio pour Android
- Une instance de l'API MovieFinder accessible en **HTTPS**, et une clé client

### Configuration

```bash
cp .env.example .env
```

```dotenv
API_BASE_URL=https://votre-backend.exemple.com
API_KEY=votre-cle-client
```

`.env` est ignoré par Git. Ses valeurs sont injectées **à la compilation** (`--dart-define-from-file`) : après une modification, relancer complètement l'application. Si la configuration manque ou est invalide, l'application affiche un écran « Configuration manquante ».

> [!WARNING]
> La clé API est embarquée dans l'application et peut en être extraite. Utiliser une clé client dédiée, révocable côté backend.

### Lancer

```bash
flutter pub get
flutter run --dart-define-from-file=.env
```

Sous IntelliJ ou Android Studio, la configuration de lancement `main.dart` passe déjà `--dart-define-from-file=.env`.

> [!NOTE]
> Sur iOS, le premier build télécharge les dépendances ML Kit (environ 340 Mo via Swift Package Manager). Les builds suivants réutilisent ce cache : éviter `flutter clean`.

## Architecture

```
lib/
├── core/                  # transversal
│   ├── config/            # .env (Env), version (AppInfo)
│   ├── error/             # AppException : hiérarchie scellée, messages en français
│   ├── network/           # client dio, conversion des erreurs ProblemDetail
│   ├── router/            # go_router, coque à onglets
│   ├── storage/           # SharedPreferences injecté
│   ├── translation/       # traduction ML Kit
│   ├── i18n/  utils/      # libellés et formats français
│   └── theme/ widgets/    # thème sombre, vues partagées
└── features/
    ├── movies/
    │   ├── data/          # MovieApi (HTTP) → MovieRepository (validation)
    │   ├── domain/        # modèles freezed
    │   └── presentation/  # recherche, détail, historique
    ├── favorites/         # favoris : état, écran, bouton
    └── about/             # page À propos
```

**Flux de données** : `dio` → `MovieApi` (HTTP et parsing, ne lève que des `AppException`) → `MovieRepository` (mêmes règles de validation que l'API, pour ne pas consommer de quota sur une saisie invalide) → providers Riverpod → écrans.

Les conventions détaillées du projet sont dans [CLAUDE.md](CLAUDE.md).

## Tests et qualité

```bash
flutter analyze
dart format lib test
flutter test                       # unitaires, widgets, accessibilité
dart run build_runner build -d     # après modification d'un modèle
```

- Les tests n'appellent **jamais** le backend : HTTP, stockage et traduction sont simulés.
- La CI (`.github/workflows/ci.yml`) vérifie à chaque push et pull request le code généré, le formatage, l'analyse statique et les tests.

<details>
<summary><strong>Régénérer les captures d'écran</strong></summary>

Sur un simulateur iOS démarré, contre le backend du `.env` (une recherche et une fiche) :

```bash
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshots_test.dart \
  --dart-define-from-file=.env -d <id-du-simulateur>
xcrun simctl status_bar booted clear
```

Les images sont écrites dans `docs/screenshots/`.
</details>

## Compiler et publier

Identifiant d'application : `tech.bassoum.moviefinder` (iOS et Android).

### APK Android (installation directe)

```bash
flutter build apk --release --dart-define-from-file=.env
cp build/app/outputs/flutter-apk/app-release.apk dist/MovieFinder-1.0.0.apk
```

`dist/` est ignoré par Git : un APK contient la clé API. Ajouter `--split-per-abi` pour produire un APK plus léger par architecture.

### Play Store

Créer une clé d'envoi hors du dépôt, puis renseigner `android/key.properties` à partir de `android/key.properties.example` :

```bash
keytool -genkey -v -keystore ~/keys/moviefinder-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
flutter build appbundle --release --dart-define-from-file=.env
```

Sans `key.properties`, la release est signée avec la clé de debug : elle s'installe mais est refusée par le Play Store.

### iOS

Choisir l'équipe de signature dans Xcode (Runner → Signing & Capabilities), puis :

```bash
flutter build ipa --dart-define-from-file=.env
```

### Icône et écran de démarrage

Sources dans `assets/icon/` ; régénération avec `dart run flutter_launcher_icons` et `dart run flutter_native_splash:create`.

## Crédits

- Données de films : [OMDb API](https://www.omdbapi.com)
- Traduction automatique : [Google ML Kit](https://developers.google.com/ml-kit/language/translation)

Conçu et développé par **Ibrahim Bassoum**.
