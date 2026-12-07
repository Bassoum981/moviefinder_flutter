import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie_finder/app.dart';
import 'package:movie_finder/features/about/about_screen.dart';

import '../../helpers/test_overrides.dart';

void main() {
  Future<void> openAbout(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: await testOverrides(),
        child: const MovieFinderApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('À propos'));
    await tester.pumpAndSettle();
  }

  testWidgets('accessible depuis la recherche, puis retour', (tester) async {
    await openAbout(tester);

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('À propos'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Développé par Ibrahim Bassoum'),
      200,
    );
    expect(find.text('Développé par Ibrahim Bassoum'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsNothing);
    expect(find.text('Recherchez un film'), findsOneWidget);
  });

  testWidgets('présente les sources et la confidentialité', (tester) async {
    await openAbout(tester);

    expect(find.text('DONNÉES'), findsOneWidget);
    expect(find.text('Informations sur les films'), findsOneWidget);
    expect(find.text('Traduction des synopsis'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('CONFIDENTIALITÉ'), 200);
    expect(find.text('Sur votre appareil'), findsOneWidget);
    expect(find.text('Via le serveur MovieFinder'), findsOneWidget);
  });

  testWidgets('ouvre les licences open source', (tester) async {
    await openAbout(tester);

    await tester.scrollUntilVisible(find.text('Licences open source'), 200);
    await tester.tap(find.text('Licences open source'));
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('affiche la version de pubspec.yaml', (tester) async {
    final pubspecVersion = RegExp(
      r'^version:\s*(\S+)\+(\d+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!;

    await openAbout(tester);

    expect(
      find.text('Version ${pubspecVersion[1]} (${pubspecVersion[2]})'),
      findsOneWidget,
    );
  });
}
