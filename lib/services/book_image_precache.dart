import 'package:flutter/material.dart';
import '../data/bible_books.dart';
import '../data/canonical_books.dart';
import '../widgets/book_card.dart';

class BookImagePrecache {
  static bool _hasPrecached = false;

  /// Expands Flutter image cache limits and precaches all book images in memory
  static void precacheAll(BuildContext context) {
    // Expand cache so all ~73 books remain decoded in RAM
    PaintingBinding.instance.imageCache.maximumSize = 300;
    PaintingBinding.instance.imageCache.maximumSizeBytes = 120 * 1024 * 1024; // 120 MB

    if (_hasPrecached) return;
    _hasPrecached = true;

    // Precache Coptic background image FIRST so HomeScreen has it ready with zero dimming
    precacheImage(
      const AssetImage('assets/images/coptic_bg.jpg'),
      context,
    );

    // Precache New Testament
    for (final b in newTestamentBooks) {
      _precacheBook(context, b.name);
    }

    // Precache Canonical books
    for (final b in canonicalBooks) {
      _precacheBook(context, b.name);
    }

    // Precache Old Testament
    for (final b in oldTestamentBooks) {
      _precacheBook(context, b.name);
    }
  }

  static void _precacheBook(BuildContext context, String bookName) {
    final path = getBookImage(bookName);
    if (path != null) {
      precacheImage(
        ResizeImage(
          AssetImage(path),
          width: 360,
        ),
        context,
      );
    }
  }
}

