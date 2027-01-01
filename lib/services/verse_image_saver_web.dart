import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSUint8Array> parts, _JSBlobOptions options);
}

extension type _JSBlobOptions._(JSObject _) implements JSObject {
  external factory _JSBlobOptions({JSString type});
}

@JS('URL.createObjectURL')
external JSString _createObjectURL(_JSBlob blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectURL(JSString url);

@JS('document.createElement')
external _JSAnchorElement _createElement(JSString tagName);

@JS('document.body')
external _JSBody? get _documentBody;

extension type _JSBody._(JSObject _) implements JSObject {
  external void appendChild(_JSAnchorElement child);
  external void removeChild(_JSAnchorElement child);
}

extension type _JSAnchorElement._(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external void click();
}

void _triggerBrowserDownload(Uint8List pngBytes, String fileName) {
  final blob = _JSBlob(
    [pngBytes.toJS].toJS,
    _JSBlobOptions(type: 'image/png'.toJS),
  );
  final url = _createObjectURL(blob);
  final anchor = _createElement('a'.toJS)
    ..href = url
    ..download = fileName.toJS;
  final body = _documentBody;
  if (body != null) {
    body.appendChild(anchor);
    anchor.click();
    body.removeChild(anchor);
  } else {
    anchor.click();
  }
  Future<void>.delayed(
    const Duration(seconds: 2),
    () => _revokeObjectURL(url),
  );
}

/// Triggers a PNG download in the browser so users can save the verse card on Web.
Future<String> saveVerseImageToDevice(Uint8List pngBytes, String fileName) async {
  _triggerBrowserDownload(pngBytes, fileName);
  return 'تم تنزيل الصورة إلى جهازك بنجاح! 🖼️✨';
}

/// Shares the PNG via Web Share API when supported, or downloads + copies text as fallback.
Future<void> shareVerseImageBytes(
  Uint8List pngBytes,
  String fileName,
  String text,
) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: fileName,
          ),
        ],
        text: text,
      ),
    );
  } catch (_) {
    _triggerBrowserDownload(pngBytes, fileName);
    await Clipboard.setData(ClipboardData(text: text));
    throw Exception('تم تنزيل الصورة ونسخ النص لأن المتصفح لا يدعم مشاركة الملفات مباشرة');
  }
}
