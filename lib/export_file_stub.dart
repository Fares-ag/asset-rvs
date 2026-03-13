/// Stub for non-web: export not supported.
Future<void> downloadTextFile(String filename, String content, String mimeType) async {
  throw UnsupportedError('Export only supported on web');
}
