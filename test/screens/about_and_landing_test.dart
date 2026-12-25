import 'package:theatretime/main.dart';
import 'package:theatretime/screens/about.dart';
import 'package:theatretime/screens/landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AboutPage', () {
    testWidgets('shows the TMDB notice and the social links',
        (tester) async {
      await tester.pumpWidget(TestProviders().wrap(const AboutPage()));

      expect(find.text('About'), findsOneWidget);
      expect(
          find.text('This product uses the TMDB API but is not endorsed or '
              'certified by TMDB.'),
          findsOneWidget);
      expect(find.byType(SocialIconContainer), findsNWidgets(7));
      expect(find.byIcon(Icons.mail), findsOneWidget);
    });
  });

  group('LandingScreen', () {
    testWidgets('shows the welcome card', (tester) async {
      await tester.pumpWidget(TestProviders().wrap(const LandingScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Theatre Time'), findsOneWidget);
      expect(find.text('GET STARTED'), findsOneWidget);
    });

    testWidgets('GET STARTED remembers the first run and opens the home page',
        (tester) async {
      await http.runWithClient(() async {
        await tester.pumpWidget(TestProviders().wrap(const LandingScreen()));
        await tester.pump(const Duration(seconds: 1));

        await tester.tap(find.text('GET STARTED'));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        // Let the home lists' 11 second fallback timers fire.
        await tester.pump(const Duration(seconds: 12));
      }, FakeBackend().client);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isFirstRun'), isFalse);
      expect(find.byType(LandingScreen), findsNothing);
      expect(find.byType(TheatreHomePage), findsOneWidget);
    });
  });
}
