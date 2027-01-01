import 'package:flutter/material.dart';

import '../data/canonical_books.dart';
import '../services/app_data.dart';
import '../widgets/book_card.dart';
import '../widgets/coptic_glass.dart';
import 'chapter_screen.dart';

class CanonicalBooksScreen extends StatelessWidget {
  const CanonicalBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: const Text('الأسفار القانونية الثانية'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark ? const Color(0xDD2C3338) : const Color(0xFFA78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622)),
            elevation: 0,
          ),
          body: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemCount: canonicalBooks.length,
            itemBuilder: (context, index) {
              final book = canonicalBooks[index];

              return buildBookCard(
                context: context,
                book: book,
                borderColor: const Color(0xFF764622),
                fallbackIconColor: const Color(0xFF764622),
                fallbackTitleColor: const Color(0xFF764622),
                fallbackCountColor: const Color(0xFF5E4128),
                fallbackIcon: Icons.auto_stories,
                onOpen: (context, book) => ChapterScreen(book: book),
              );
            },
          ),
        ),
      ),
    );
  }
}
