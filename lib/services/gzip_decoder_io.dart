import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

/// Decodes gzipped (or transparently decompressed) UTF-8 bytes on IO platforms.
String decodeGzipUtf8Sync(Uint8List bytes) {
  if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
    return utf8.decode(gzip.decode(bytes));
  }
  return utf8.decode(bytes);
}

/// Async wrapper for gzip UTF-8 decoding on IO platforms.
Future<String> decodeGzipUtf8(Uint8List bytes) async {
  return decodeGzipUtf8Sync(bytes);
}
