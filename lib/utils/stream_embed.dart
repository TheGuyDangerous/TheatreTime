import 'dart:convert';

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

Uri embedDataUri(String streamUrl) =>
    Uri.dataFromString(buildEmbedHtml(streamUrl), mimeType: 'text/html');
