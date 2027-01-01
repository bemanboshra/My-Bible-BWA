import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Notification')
extension type _JSNotification._(JSObject _) implements JSObject {
  external factory _JSNotification(
    JSString title,
    _JSNotificationOptions options,
  );
  external static JSString get permission;
  external static JSPromise<JSString> requestPermission();
}

extension type _JSNotificationOptions._(JSObject _) implements JSObject {
  external factory _JSNotificationOptions({
    JSString body,
    JSString icon,
    JSString lang,
    JSString dir,
  });
}

@JS('globalThis')
external JSObject get _globalThis;

/// Displays an immediate browser notification on Web when supported and granted.
/// Returns `'shown'`, `'denied'`, or `'unsupported'`.
Future<String> showWebNotification({
  required String title,
  required String body,
}) async {
  if (!_globalThis.has('Notification')) {
    return 'unsupported';
  }
  var permission = _JSNotification.permission.toDart;
  if (permission == 'default') {
    permission = (await _JSNotification.requestPermission().toDart).toDart;
  }
  if (permission != 'granted') {
    return 'denied';
  }
  _JSNotification(
    title.toJS,
    _JSNotificationOptions(
      body: body.toJS,
      icon: 'icons/Icon-192.png'.toJS,
      lang: 'ar'.toJS,
      dir: 'rtl'.toJS,
    ),
  );
  return 'shown';
}
