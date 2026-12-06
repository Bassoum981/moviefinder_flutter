import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:movie_finder/core/storage/preferences.dart';
import 'package:movie_finder/core/translation/translator.dart';
import 'package:movie_finder/features/movies/data/movie_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_translator.dart';

/// Overrides communs des tests widget : stockage en mémoire (avec valeurs
/// initiales optionnelles), repository et traducteur factices.
Future<List<Override>> testOverrides({
  MovieRepository? repository,
  TextTranslator? translator,
  Map<String, Object> preferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    translatorProvider.overrideWithValue(translator ?? FakeTranslator()),
    if (repository != null)
      movieRepositoryProvider.overrideWithValue(repository),
  ];
}
