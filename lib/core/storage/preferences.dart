import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Instance chargée dans `main()` avant le premier rendu, puis injectée par
/// override : l'accès est ensuite synchrone partout.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider doit être surchargé (voir main.dart).',
  ),
);
