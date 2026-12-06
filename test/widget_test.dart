import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_finder/app.dart';

void main() {
  testWidgets("L'application démarre sur l'écran de recherche", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MovieFinderApp()));
    await tester.pumpAndSettle();

    expect(find.text('MovieFinder'), findsOneWidget);
    expect(find.text('Recherchez un film'), findsOneWidget);
  });
}
