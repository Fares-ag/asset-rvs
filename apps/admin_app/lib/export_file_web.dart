/// Web implementation: trigger browser download via data URL.
import 'dart:convert';
import 'dart:html' as html;

Future<void> downloadTextFile(String filename, String content, String mimeType) async {
  final bytes = utf8.encode(content);
  final b64 = base64Encode(bytes);
  final dataUri = 'data:$mimeType;base64,$b64';
  final anchor = html.AnchorElement()
    ..href = dataUri
    ..download = filename
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}
