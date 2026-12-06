import 'dart:async';

import 'package:movie_finder/core/translation/translator.dart';

/// Traducteur factice : préfixe `[fr] `, ou échoue si [fail] est vrai.
class FakeTranslator implements TextTranslator {
  FakeTranslator({this.fail = false, this.pending});

  final bool fail;

  /// Si fourni, la traduction attend ce futur (pour tester l'état en cours).
  final Future<void>? pending;

  int calls = 0;

  @override
  Future<String> translate(String text) async {
    calls++;
    if (pending != null) await pending;
    if (fail) throw StateError('modèle indisponible');
    return '[fr] $text';
  }

  @override
  Future<void> close() async {}
}
