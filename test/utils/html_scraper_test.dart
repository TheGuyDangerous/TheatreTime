import 'dart:io';

import 'package:theatretime/utils/html_scraper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _page = '''
<html><body>
  <h2 class="news-article__title">
    <a class="tracked-offsite-link" href="https://example.com/a">First story</a>
  </h2>
  <h2 class="news-article__title">
    <a class="tracked-offsite-link" href="https://example.com/b">Second story</a>
  </h2>
  <h2 class="news-article__title"><a href="https://example.com/c">Not tracked</a></h2>
  <img class="news-article__image" src="https://img.example.com/1.jpg">
</body></html>
''';

void main() {
  group('HtmlScraper.loadWebPage', () {
    test('requests baseUrl + route and parses the page', () async {
      final requested = <Uri>[];
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((request) async {
        requested.add(request.url);
        return http.Response(_page, 200);
      }));

      expect(await scraper.loadWebPage('/news/movie'), isTrue);
      expect(scraper.hasPage, isTrue);
      expect(requested, [Uri.parse('https://imdb.com/news/movie')]);
    });

    test('returns false for a non-2xx response', () async {
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((_) async => http.Response('nope', 503)));

      expect(await scraper.loadWebPage('/news/tv'), isFalse);
      expect(scraper.hasPage, isFalse);
      expect(scraper.getElement('a', ['href']), isEmpty);
    });

    test('returns false instead of throwing on a network error', () async {
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient(
              (_) async => throw const SocketException('offline')));

      expect(await scraper.loadWebPage('/news/tv'), isFalse);
      expect(scraper.hasPage, isFalse);
    });

    test('a failed reload drops the previously loaded page', () async {
      var status = 200;
      final scraper = HtmlScraper('https://imdb.com',
          client: MockClient((_) async => http.Response(_page, status)));

      await scraper.loadWebPage('/news/movie');
      status = 500;
      await scraper.loadWebPage('/news/movie');

      expect(scraper.getElement('h2', []), isEmpty);
    });

    test('uses the zone client from http.runWithClient by default', () async {
      final scraper = HtmlScraper('https://2embed.biz');
      final loaded = await http.runWithClient(
        () => scraper.loadWebPage('/play/movie.php?imdb=tt0111161'),
        () => MockClient((request) async {
          expect(request.url.toString(),
              'https://2embed.biz/play/movie.php?imdb=tt0111161');
          return http.Response('<video id="player"></video>', 200);
        }),
      );

      expect(loaded, isTrue);
    });
  });

  group('HtmlScraper.getElement', () {
    late HtmlScraper scraper;

    setUp(() {
      scraper = HtmlScraper('https://imdb.com')..loadHtml(_page);
    });

    test('returns web_scraper-shaped maps with text and attributes', () {
      final links = scraper.getElement(
          'h2.news-article__title > a.tracked-offsite-link', ['href']);

      expect(links, hasLength(2));
      expect(links.first['title'], 'First story');
      expect(links.first['attributes'], {'href': 'https://example.com/a'});
      expect(links.last['attributes']['href'], 'https://example.com/b');
    });

    test('maps missing attributes to null', () {
      final images =
          scraper.getElement('img.news-article__image', ['src', 'alt']);

      expect(images.single['attributes'],
          {'src': 'https://img.example.com/1.jpg', 'alt': null});
    });

    test('returns an empty list when nothing matches', () {
      expect(scraper.getElement('#player > source', ['src']), isEmpty);
    });

    test('returns an empty list before any page is loaded', () {
      expect(HtmlScraper('https://imdb.com').getElement('a', ['href']),
          isEmpty);
    });
  });
}
