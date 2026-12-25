import 'dart:io';

import 'package:theatretime/screens/news_screen.dart';
import 'package:theatretime/utils/html_scraper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _article(int i) => '''
  <article>
    <h2 class="news-article__title">
      <a class="tracked-offsite-link" href="https://example.com/$i">Headline $i</a>
    </h2>
    <img class="news-article__image" src="https://img.example.com/$i.jpg">
    <ul class="news-article__header-detail">
      <li class="ipl-inline-list__item">
        <a class="tracked-offsite-link" href="https://source$i.example">Source $i</a>
      </li>
    </ul>
  </article>
''';

Widget _host(HtmlScraper scraper) => MaterialApp(
      home: Scaffold(
        body: NewsView(newsType: '/news/movie', scraper: scraper),
      ),
    );

void main() {
  group('NewsView', () {
    testWidgets('lists the scraped headlines with their source',
        (tester) async {
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((_) async => http.Response(
              '<html><body>${_article(1)}${_article(2)}</body></html>',
              200)));

      await tester.pumpWidget(_host(scraper));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.text('Headline 1'), findsOneWidget);
      expect(find.text('Source 1'), findsOneWidget);
      expect(find.text('Headline 2'), findsOneWidget);
      expect(find.text('Source 2'), findsOneWidget);
    });

    testWidgets('loads the page once instead of on every rebuild',
        (tester) async {
      final requests = <Uri>[];
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((request) async {
        requests.add(request.url);
        return http.Response('<html>${_article(1)}</html>', 200);
      }));

      await tester.pumpWidget(_host(scraper));
      await tester.pumpAndSettle();
      // Rebuild a few more times; the old build() fetched again every time.
      for (var i = 0; i < 3; i++) {
        await tester.pumpWidget(_host(scraper));
        await tester.pump(const Duration(seconds: 1));
      }

      expect(requests, [Uri.parse('https://imdb.com/news/movie')]);
    });

    testWidgets('shows a message instead of spinning when the load fails',
        (tester) async {
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient(
              (_) async => throw const SocketException('offline')));

      await tester.pumpWidget(_host(scraper));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('No news to show right now.'), findsOneWidget);
    });

    testWidgets('skips rows that are missing an image or a source',
        (tester) async {
      // Two headlines but only one image: the old code indexed past the end
      // of the image list.
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((_) async => http.Response('''
<html><body>
  ${_article(1)}
  <h2 class="news-article__title">
    <a class="tracked-offsite-link" href="https://example.com/x">Orphan</a>
  </h2>
</body></html>
''', 200)));

      await tester.pumpWidget(_host(scraper));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Headline 1'), findsOneWidget);
      expect(find.text('Orphan'), findsNothing);
    });
  });
}
