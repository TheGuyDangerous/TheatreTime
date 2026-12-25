import 'package:TheatreTime/screens/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

void main() {
  late TestProviders providers;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    providers = TestProviders();
  });

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  testWidgets('shows every setting with its current value', (tester) async {
    await tester.pumpWidget(providers.wrap(const Settings()));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Include Adult'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Image quality'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Default home screen'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
  });

  testWidgets('dark mode switch updates the theme and is saved',
      (tester) async {
    await tester.pumpWidget(providers.wrap(const Settings()));

    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();

    expect(providers.theme.darktheme, isTrue);
    expect((await prefs()).getBool('themeStatus'), isTrue);
    final body = tester.widget<Material>(find
        .ancestor(of: find.byType(Column), matching: find.byType(Material))
        .first);
    expect(body.color, const Color(0xFF202124));
  });

  testWidgets('include adult switch is saved', (tester) async {
    await tester.pumpWidget(providers.wrap(const Settings()));

    await tester.tap(find.text('Include Adult'));
    await tester.pumpAndSettle();

    expect(providers.adult.isAdult, isTrue);
    expect((await prefs()).getBool('adultStatus'), isTrue);
  });

  testWidgets('image quality choice is saved', (tester) async {
    await tester.pumpWidget(providers.wrap(const Settings()));

    await tester.tap(find.text('Low'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();

    expect(providers.image.imageQuality, 'original/');
    expect((await prefs()).getString('w500/'), 'original/');
    expect(find.text('High'), findsOneWidget);
  });

  testWidgets('default home screen choice is saved', (tester) async {
    await tester.pumpWidget(providers.wrap(const Settings()));

    await tester.tap(find.text('Movies'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('News').last);
    await tester.pumpAndSettle();

    expect(providers.home.defaultValue, 2);
    expect((await prefs()).getInt('defaultStatus'), 2);
  });
}
