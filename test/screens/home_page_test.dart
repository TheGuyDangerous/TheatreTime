import 'package:TheatreTime/main.dart';
import 'package:TheatreTime/screens/landing_screen.dart';
import 'package:TheatreTime/screens/news_screen.dart';
import 'package:TheatreTime/screens/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

/// Lets the first requests answer, then the lists' 11 second "request
/// failed" timers fire so no timer outlives the test.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  await tester.pump(const Duration(seconds: 12));
}

/// GButton paints its icon twice (for the active-tab animation).
Finder _navIcon(IconData icon) =>
    find.descendant(of: find.byType(GNav), matching: find.byIcon(icon)).first;

int _homeTab(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack).first).index!;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TheatreHomePage', () {
    testWidgets('builds every tab against the mocked backend',
        (tester) async {
      final backend = FakeBackend();
      final providers = TestProviders();

      await http.runWithClient(() async {
        await tester.pumpWidget(providers.wrap(const TheatreHomePage()));
        await _settle(tester);
      }, backend.client);

      expect(tester.takeException(), isNull);
      expect(find.text('Theatre Time'), findsOneWidget);
      expect(_homeTab(tester), 0);
      // All four tabs live in the IndexedStack, so the news tab loads too.
      expect(find.byType(NewsView, skipOffstage: false), findsNWidgets(3));
      expect(backend.requests.map((u) => u.host).toSet(),
          {'api.themoviedb.org', 'imdb.com'});
    });

    testWidgets('opens on the default home screen from the settings',
        (tester) async {
      final providers = TestProviders()..home.defaultValue = 2;

      await http.runWithClient(() async {
        await tester.pumpWidget(providers.wrap(const TheatreHomePage()));
        await _settle(tester);
      }, FakeBackend().client);

      expect(_homeTab(tester), 2);
    });

    testWidgets('switches tabs from the bottom navigation bar',
        (tester) async {
      final providers = TestProviders();

      await http.runWithClient(() async {
        await tester.pumpWidget(providers.wrap(const TheatreHomePage()));
        await _settle(tester);

        await tester.tap(_navIcon(FontAwesomeIcons.tv.data));
        await tester.pump(const Duration(milliseconds: 500));
        expect(_homeTab(tester), 1);

        await tester.tap(_navIcon(FontAwesomeIcons.compass.data));
        await tester.pump(const Duration(milliseconds: 500));
        await _settle(tester);
      }, FakeBackend().client);

      expect(_homeTab(tester), 3);
    });
  });

  testWidgets('drawer opens and leads to the settings', (tester) async {
    final providers = TestProviders();

    await http.runWithClient(() async {
      await tester.pumpWidget(providers.wrap(const TheatreHomePage()));
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }, FakeBackend().client);

    expect(tester.takeException(), isNull);
    expect(find.byType(Settings), findsOneWidget);
  });

  group('TheatreTime', () {
    testWidgets('shows the landing screen on first launch', (tester) async {
      final providers = TestProviders();

      await http.runWithClient(() async {
        await tester.pumpWidget(TheatreTime(
          theme: providers.theme,
          mixpanel: providers.mixpanel,
          adult: providers.adult,
          home: providers.home,
          image: providers.image,
        ));
        await tester.pump();
        await tester.pump();
      }, FakeBackend().client);

      expect(find.byType(LandingScreen), findsOneWidget);
      expect(find.text('GET STARTED'), findsOneWidget);

      // Disposing the app used to trip "_TheatreTimeState.dispose failed to
      // call super.dispose" because of a stray ChangeNotifier mixin.
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('goes straight to the home page after the first run',
        (tester) async {
      SharedPreferences.setMockInitialValues({'isFirstRun': false});
      final providers = TestProviders();

      await http.runWithClient(() async {
        await tester.pumpWidget(TheatreTime(
          theme: providers.theme,
          mixpanel: providers.mixpanel,
          adult: providers.adult,
          home: providers.home,
          image: providers.image,
        ));
        await _settle(tester);
      }, FakeBackend().client);

      expect(find.byType(LandingScreen), findsNothing);
      expect(find.byType(TheatreHomePage), findsOneWidget);
    });
  });
}
