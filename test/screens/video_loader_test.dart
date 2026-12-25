import 'package:TheatreTime/provider/darktheme_provider.dart';
import 'package:TheatreTime/screens/movie_video_loader.dart';
import 'package:TheatreTime/screens/tv_video_loader.dart';
import 'package:TheatreTime/utils/html_scraper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const _notFound = 'Couldn\'t find the video on the server :(';

/// A home screen with a button that opens [loader], like the stream
/// select screens do.
Widget _launcher(Widget loader) => ChangeNotifierProvider(
      create: (_) => DarkthemeProvider(),
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => loader)),
              child: const Text('Watch'),
            ),
          ),
        ),
      ),
    );

/// Opens the loader and lets the scrape, the pop and the snack bar run.
Future<void> _openLoader(WidgetTester tester, Widget loader) async {
  await tester.pumpWidget(_launcher(loader));
  await tester.tap(find.text('Watch'));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('MovieVideoLoader', () {
    testWidgets('scrapes the 2embed movie page for the IMDb id',
        (tester) async {
      final requests = <Uri>[];
      final scraper = HtmlScraper('https://2embed.biz',
          client: MockClient((request) async {
        requests.add(request.url);
        return http.Response('<html><video id="player"></video></html>', 200);
      }));

      await _openLoader(
          tester,
          MovieVideoLoader(
              imdbID: 'tt0111161',
              videoTitle: 'The Shawshank Redemption',
              isDark: false,
              scraper: scraper));

      expect(requests,
          [Uri.parse('https://2embed.biz/play/movie.php?imdb=tt0111161')]);
    });

    testWidgets('goes back and says so when the page has no video source',
        (tester) async {
      final scraper = HtmlScraper('https://2embed.biz',
          client: MockClient((_) async =>
              http.Response('<html><video id="player"></video></html>', 200)));

      await _openLoader(
          tester,
          MovieVideoLoader(
              imdbID: 'tt0111161',
              videoTitle: 'The Shawshank Redemption',
              isDark: false,
              scraper: scraper));

      expect(tester.takeException(), isNull);
      expect(find.byType(MovieVideoLoader), findsNothing);
      expect(find.text('Watch'), findsOneWidget);
      expect(find.text(_notFound), findsOneWidget);
    });

    testWidgets('goes back and says so when the page fails to load',
        (tester) async {
      final scraper = HtmlScraper('https://2embed.biz',
          client: MockClient((_) async => http.Response('gone', 404)));

      await _openLoader(
          tester,
          MovieVideoLoader(
              imdbID: 'tt0111161',
              videoTitle: 'The Shawshank Redemption',
              isDark: true,
              scraper: scraper));

      expect(tester.takeException(), isNull);
      expect(find.byType(MovieVideoLoader), findsNothing);
      expect(find.text(_notFound), findsOneWidget);
    });
  });

  group('TVVideoLoader', () {
    testWidgets('asks for the season and episode and handles a missing source',
        (tester) async {
      final requests = <Uri>[];
      final scraper = HtmlScraper('https://2embed.biz',
          client: MockClient((request) async {
        requests.add(request.url);
        return http.Response('<html></html>', 200);
      }));

      await _openLoader(
          tester,
          TVVideoLoader(
              imdbID: 'tt0903747',
              videoTitle: 'Breaking Bad',
              seasonNumber: 1,
              episodeNumber: 2,
              isDark: false,
              scraper: scraper));

      expect(requests, [
        Uri.parse(
            'https://2embed.biz/play/series.php?imdb=tt0903747&sea=1&epi=2')
      ]);
      expect(tester.takeException(), isNull);
      expect(find.byType(TVVideoLoader), findsNothing);
      expect(find.text(_notFound), findsOneWidget);
    });
  });
}
