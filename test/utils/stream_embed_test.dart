import 'package:TheatreTime/utils/stream_embed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildEmbedHtml', () {
    test('embeds the stream URL in a full-size iframe', () {
      final html = buildEmbedHtml('https://www.2embed.to/embed/tmdb/movie?id=550');

      expect(html, contains('<iframe'));
      expect(html,
          contains('src="https://www.2embed.to/embed/tmdb/movie?id=550"'));
      expect(html, contains('width="100%"'));
      expect(html, contains('height="100%"'));
      expect(html, contains('allowfullscreen'));
    });

    test('escapes the URL so it cannot break out of the src attribute', () {
      final html = buildEmbedHtml(
          'https://example.com/tv?id=1&s=2&e=3"><script>alert(1)</script>');

      expect(html, contains('id=1&amp;s=2&amp;e=3&quot;&gt;&lt;script&gt;'));
      expect(html, isNot(contains('<script>')));
    });
  });

  group('embedDataUri', () {
    test('is a text/html data URI that decodes back to the page', () {
      const url = 'https://www.2embed.to/embed/tmdb/tv?id=1399&s=1&e=1';
      final uri = embedDataUri(url);

      expect(uri.scheme, 'data');
      expect(uri.data!.mimeType, 'text/html');
      expect(uri.data!.contentAsString(), buildEmbedHtml(url));
    });
  });
}
