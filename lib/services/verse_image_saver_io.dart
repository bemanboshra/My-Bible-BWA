import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

/// Saves a rendered verse card PNG to the device gallery on mobile/desktop IO.
Future<String> saveVerseImageToDevice(Uint8List pngBytes, String fileName) async {
  final hasPermission = await Gal.hasPermission();
  if (!hasPermission) {
    final granted = await Gal.requestPermission();
    if (!granted) {
      throw Exception('يرجى منح الإذن للتطبيق لحفظ الصورة في المعرض');
    }
  }

  final tempDir = Directory.systemTemp;
  final file = File('${tempDir.path}/$fileName');
  await file.writeAsBytes(pngBytes);

  try {
    await Gal.putImage(file.path, album: 'My Bible');
  } on GalException catch (e) {
    throw Exception('تعذر حفظ الصورة: ${e.type.message}');
  }

  return 'تم حفظ الصورة في ألبوم المعرض بنجاح! 🖼️✨';
}

/// Shares a rendered verse card PNG using native share sheet on IO platforms.
Future<void> shareVerseImageBytes(
  Uint8List pngBytes,
  String fileName,
  String text,
) async {
  final tempDir = Directory.systemTemp;
  final file = File('${tempDir.path}/$fileName');
  await file.writeAsBytes(pngBytes);

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path)],
      text: text,
    ),
  );
}
