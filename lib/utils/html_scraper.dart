import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

class HtmlScraper {
  HtmlScraper(this.baseUrl, {this.client});

  final String baseUrl;

  final http.Client? client;
  Document? _document;

  bool get hasPage => _document != null;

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

  void loadHtml(String html) => _document = html_parser.parse(html);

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
