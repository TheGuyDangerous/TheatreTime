import 'dart:convert';

import 'package:theatretime/constants/theme_data.dart';
import 'package:theatretime/provider/adultmode_provider.dart';
import 'package:theatretime/provider/darktheme_provider.dart';
import 'package:theatretime/provider/default_home_provider.dart';
import 'package:theatretime/provider/imagequality_provider.dart';
import 'package:theatretime/provider/mixpanel_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:provider/provider.dart';

/// The app-wide providers that screens read, with in-memory defaults.
class TestProviders {
  TestProviders({bool darkTheme = false}) {
    // Mixpanel.init talks to the platform; a bare instance is enough for
    // screens that only read the provider.
    mixpanel.mixpanel = Mixpanel('test-token');
    theme.darktheme = darkTheme;
  }

  final adult = AdultmodeProvider();
  final theme = DarkthemeProvider();
  final image = ImagequalityProvider();
  final mixpanel = MixpanelProvider();
  final home = DeafultHomeProvider();

  /// Wraps [child] in the providers and a themed [MaterialApp], the way
  /// `TheatreTime` does.
  Widget wrap(Widget child) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: adult),
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: image),
          ChangeNotifierProvider.value(value: mixpanel),
          ChangeNotifierProvider.value(value: home),
        ],
        child: Consumer<DarkthemeProvider>(
          builder: (context, theme, _) => MaterialApp(
            theme: Styles.themeData(theme.darktheme, context),
            home: child,
          ),
        ),
      );
}

/// A fake TMDB / IMDb backend: every TMDB call gets an empty page of
/// results, every other host an empty HTML page. Records what was asked.
class FakeBackend {
  final requests = <Uri>[];

  http.Client client() => MockClient((request) async {
        requests.add(request.url);
        if (request.url.host == 'api.themoviedb.org') {
          return http.Response(
              jsonEncode({'page': 1, 'results': [], 'genres': []}), 200,
              headers: {'content-type': 'application/json'});
        }
        return http.Response('<html><body></body></html>', 200);
      });
}
