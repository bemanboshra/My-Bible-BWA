import 'package:flutter/material.dart';

import '../data/bible_books.dart';
import '../services/app_data.dart';
import '../widgets/book_card.dart';
import '../widgets/coptic_glass.dart';
import 'chapter_screen.dart';

class OldTestamentScreen extends StatelessWidget {
  const OldTestamentScreen({super.key});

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
            title: const Text('العهد القديم'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark ? const Color(0xDD2C3338) : const Color(0xFFA78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                      ? const Color(0xFFF1EDE5)
                      : const Color.fromARGB(255, 101, 68, 42)),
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
            itemCount: oldTestamentBooks.length,
            itemBuilder: (context, index) {
              final book = oldTestamentBooks[index];

              return buildBookCard(
                context: context,
                book: book,
                borderColor: const Color.fromARGB(255, 233, 127, 46),
                fallbackIconColor: const Color.fromARGB(255, 237, 138, 63),
                fallbackTitleColor: const Color.fromARGB(255, 238, 142, 68),
                fallbackCountColor: const Color.fromARGB(255, 242, 150, 69),
                fallbackIcon: Icons.menu_book,
                onOpen: (context, book) => ChapterScreen(book: book),
              );
            },
          ),
        ),
      ),
    );
  }
}
