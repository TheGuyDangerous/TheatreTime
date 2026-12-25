import 'dart:convert';

/// Builds the HTML page that hosts a streaming provider's embed player.
///
/// The page is loaded into an `InAppWebView` as a `data:` URI, so the embed
/// runs inside an iframe that fills the whole web view.
String buildEmbedHtml(String streamUrl) {
  final src = const HtmlEscape(HtmlEscapeMode.attribute).convert(streamUrl);
  return '''
<html>
<header>
<meta name="viewport"
content="maximum-scale=1.0,minimum-scale=1.0,user-scalable=0,width=device-width,initial-scale=1.0"/>
</header>
<body style="margin:0;background-color:#FFF;">
<iframe
frameborder="0"
width="100%"
height="100%"
src="$src"
allowfullscreen>
</iframe>
</body>
</html>
''';
}

/// The `data:` URI that the stream web views load.
Uri embedDataUri(String streamUrl) =>
    Uri.dataFromString(buildEmbedHtml(streamUrl), mimeType: 'text/html');
