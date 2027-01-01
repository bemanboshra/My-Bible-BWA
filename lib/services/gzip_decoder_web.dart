import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('DecompressionStream')
extension type _JSDecompressionStream._(JSObject _) implements JSObject {
  external factory _JSDecompressionStream(JSString format);
}

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSUint8Array> parts);
  external _JSReadableStream stream();
}

extension type _JSReadableStream._(JSObject _) implements JSObject {
  external JSObject pipeThrough(JSObject transform);
}

@JS('Response')
extension type _JSResponse._(JSObject _) implements JSObject {
  external factory _JSResponse(JSObject body);
  external JSPromise<JSString> text();
}

/// Synchronous path is unused on Web; async browser DecompressionStream is used.
String decodeGzipUtf8Sync(Uint8List bytes) {
  if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
    throw UnsupportedError('Use decodeGzipUtf8() asynchronously on Web.');
  }
  return utf8.decode(bytes);
}

/// Decompresses gzip UTF-8 bytes using the browser's native DecompressionStream.
Future<String> decodeGzipUtf8(Uint8List bytes) async {
  // Handle servers/CDNs that transparently gunzip .json.gz via Content-Encoding.
  if (bytes.length < 2 || bytes[0] != 0x1f || bytes[1] != 0x8b) {
    return utf8.decode(bytes);
  }
  final blob = _JSBlob([bytes.toJS].toJS);
  final ds = _JSDecompressionStream('gzip'.toJS);
  final decompressedStream = blob.stream().pipeThrough(ds);
  final response = _JSResponse(decompressedStream);
  final jsText = await response.text().toDart;
  return jsText.toDart;
}
