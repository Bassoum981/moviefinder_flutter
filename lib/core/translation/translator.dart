import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Traduction anglais → français.
abstract interface class TextTranslator {
  /// Lève une exception si la traduction est impossible (modèle non
  /// téléchargé et hors ligne, plateforme non supportée…).
  Future<String> translate(String text);

  Future<void> close();
}

/// Traduction hors ligne via Google ML Kit. Le modèle français (≈ 30 Mo) est
/// téléchargé automatiquement à la première traduction, puis réutilisé.
class MlKitTranslator implements TextTranslator {
  OnDeviceTranslator? _translator;

  OnDeviceTranslator get _instance => _translator ??= OnDeviceTranslator(
    sourceLanguage: TranslateLanguage.english,
    targetLanguage: TranslateLanguage.french,
  );

  @override
  Future<String> translate(String text) async {
    try {
      return await _instance.translateText(text);
    } catch (e) {
      debugPrint('[MlKitTranslator] échec de traduction : $e');
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    await _translator?.close();
    _translator = null;
  }
}

final translatorProvider = Provider<TextTranslator>((ref) {
  final translator = MlKitTranslator();
  ref.onDispose(translator.close);
  return translator;
});

/// Traduction française d'un texte, gardée en mémoire 30 min après usage.
final translationProvider = FutureProvider.autoDispose.family<String, String>((
  ref,
  text,
) async {
  final translated = await ref.watch(translatorProvider).translate(text);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 30), link.close);
  ref.onDispose(timer.cancel);
  return translated;
}, retry: (_, _) => null);
