import 'package:flutter/material.dart';

import '../data/bible_books.dart';
import '../models/bible_book.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  Widget build(BuildContext context) {
    final currentBook = AppData.getCurrentBook();

    final oldCompleted = AppData.getTestamentCompletedCount(oldTestamentBooks);

    final oldTotal = AppData.getTestamentTotalChapters(oldTestamentBooks);

    final newCompleted = AppData.getTestamentCompletedCount(newTestamentBooks);

    final newTotal = AppData.getTestamentTotalChapters(newTestamentBooks);

    final totalCompleted = AppData.getTotalCompletedChapters();

    final totalChapters = AppData.getTotalBibleChapters();

    BibleBook? currentBookData;

    if (currentBook != null) {
      for (final book in oldTestamentBooks) {
        if (book.name == currentBook) {
          currentBookData = book;
          break;
        }
      }

      if (currentBookData == null) {
        for (final book in newTestamentBooks) {
          if (book.name == currentBook) {
            currentBookData = book;
            break;
          }
        }
      }
    }

    final currentCompleted = currentBookData == null
        ? 0
        : AppData.getBookCompletedCount(currentBookData.name);

    final currentTotal = currentBookData?.chapters ?? 0;

    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? Colors.transparent
              : (isDark ? const Color(0xFF171A1F) : const Color(0xFFF4EBDD)),
          appBar: AppBar(
            title: const Text('نسبة الإنجاز'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark
                      ? const Color(0xDD2C3338)
                      : const Color.fromARGB(255, 150, 124, 88)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                      ? const Color(0xFFF1EDE5)
                      : const Color.fromARGB(255, 76, 52, 37)),
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _progressCard(
                  title: currentBook ?? 'الكتاب الحالي',
                  completed: currentCompleted,
                  total: currentTotal,
                  icon: Icons.menu_book,
                  large: true,
                  isCoptic: isCoptic,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _progressCard(
                        title: 'العهد الجديد',
                        completed: newCompleted,
                        total: newTotal,
                        icon: Icons.auto_stories,
                        isCoptic: isCoptic,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _progressCard(
                        title: 'العهد القديم',
                        completed: oldCompleted,
                        total: oldTotal,
                        icon: Icons.menu_book,
                        isCoptic: isCoptic,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _progressCard(
                  title: 'الكتاب المقدس بالكامل',
                  completed: totalCompleted,
                  total: totalChapters,
                  icon: Icons.library_books,
                  large: true,
                  isCoptic: isCoptic,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progressCard({
    required String title,
    required int completed,
    required int total,
    required IconData icon,
    bool large = false,
    bool isCoptic = false,
    bool isDark = false,
  }) {
    final percentage = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isCoptic
            ? const Color(0xD6140D07)
            : (isDark ? const Color(0xFF252B30) : const Color(0xFFD7B47A)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCoptic
              ? const Color(0x99E5B56A)
              : const Color.fromARGB(255, 237, 138, 62),
          width: isCoptic ? 1.2 : 1.0,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: large ? 40 : 32,
            color: isCoptic
                ? CopticColors.goldAccent
                : const Color.fromARGB(255, 237, 138, 62),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isCoptic
                    ? CopticColors.ivoryText
                    : const Color.fromARGB(255, 231, 131, 54),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: large ? 130 : 95,
            height: large ? 130 : 95,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: large ? 130 : 95,
                  height: large ? 130 : 95,
                  child: CircularProgressIndicator(
                    value: percentage,
                    strokeWidth: 9,
                    backgroundColor: isCoptic
                        ? const Color(0x33E5B56A)
                        : const Color(0xFFFFF0D0),
                    color: isCoptic
                        ? const Color(0xFFE5B56A)
                        : const Color.fromARGB(255, 58, 243, 52),
                  ),
                ),
                Text(
                  '${(percentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: large ? 25 : 19,
                    fontWeight: FontWeight.bold,
                    color: isCoptic
                        ? CopticColors.brightGold
                        : const Color.fromARGB(255, 242, 131, 45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$completed من $total إصحاح',
              style: TextStyle(
                color: isCoptic
                    ? CopticColors.subGoldText
                    : const Color.fromARGB(255, 237, 142, 59),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
