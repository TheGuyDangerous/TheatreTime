import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

/// A small HTML scraper that replaces the unmaintained `web_scraper` package
/// (which pinned `http` to 0.13 and blocked the upgrade to Dart 3).
///
/// [getElement] returns the same shape `web_scraper` did, so existing callers
/// keep working: `{'title': <element text>, 'attributes': {<name>: <value>}}`.
class HtmlScraper {
  HtmlScraper(this.baseUrl, {this.client});

  /// Scheme and host, e.g. `https://imdb.com`. Routes are appended to it.
  final String baseUrl;

  /// HTTP client to use. When null the top-level `http.get` is used, which
  /// honours `http.runWithClient` overrides.
  final http.Client? client;
  Document? _document;

  /// Whether a page has been loaded successfully.
  bool get hasPage => _document != null;

  /// Fetches `baseUrl + route` and parses it.
  ///
  /// Returns `false` (and keeps no page) when the request fails or the server
  /// answers with a non-2xx status, instead of throwing like `web_scraper` did.
  Future<bool> loadWebPage(String route) async {
    _document = null;
    final uri = Uri.parse('$baseUrl$route');
    try {
      final client = this.client;
      final response = client == null
          ? await http.get(uri).timeout(const Duration(seconds: 15))
          : await client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return false;
      }
      _document = html_parser.parse(response.body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Parses [html] directly, without a network request.
  void loadHtml(String html) => _document = html_parser.parse(html);

  /// Returns every element matching the CSS [selector], with the requested
  /// [attributes]. Returns an empty list when no page is loaded.
  List<Map<String, dynamic>> getElement(
      String selector, List<String> attributes) {
    final document = _document;
    if (document == null) return [];
    return [
      for (final element in document.querySelectorAll(selector))
        {
          'title': element.text,
          'attributes': <String, dynamic>{
            for (final name in attributes) name: element.attributes[name],
          },
        },
    ];
  }
}
