import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_finder/app.dart';

import 'helpers/test_overrides.dart';

void main() {
  testWidgets("L'application démarre sur l'écran de recherche", (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: await testOverrides(),
        child: const MovieFinderApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MovieFinder'), findsOneWidget);
    expect(find.text('Recherchez un film'), findsOneWidget);
  });
}
