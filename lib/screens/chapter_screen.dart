import 'package:flutter/material.dart';

import '../data/bible_books.dart';
import '../models/bible_book.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import 'reading_screen.dart';
import 'chapter_commentary_screen.dart';
import 'commentary_screen.dart';
import '../widgets/book_intro_card.dart';

class ChapterScreen extends StatefulWidget {
  final BibleBook book;
  final int? initialChapter;

  const ChapterScreen({
    super.key,
    required this.book,
    this.initialChapter,
  });

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  final ScrollController _scrollController = ScrollController();

  bool get _isNewTestament =>
      newTestamentBooks.any((b) => b.name == widget.book.name);

  @override
  void initState() {
    super.initState();

    if (widget.initialChapter != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToCurrentChapter();
      });
    }
  }

  void _scrollToCurrentChapter() {
    final chapter = widget.initialChapter!;

    final chapterIndex =
        widget.book.availableChapters.indexOf(chapter);

    if (chapterIndex == -1) return;

    // 135px is approx height of progress card header in slivers
    final offset = 135.0 + (chapterIndex * 105.0);

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        offset.clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = AppData.getBookCompletedCount(
      widget.book.name,
    );

    final totalChapters =
        widget.book.availableChapters.length;

    final double percentage =
        totalChapters == 0 ? 0.0 : completed / totalChapters;

    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          body: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: false,
                snap: false,
                title: Text(
                  widget.book.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                backgroundColor: isCoptic
                    ? const Color(0x6618100A)
                    : (isDark
                        ? const Color(0xDD2C3338)
                        : const Color(0xFFA78A62)),
                foregroundColor: isCoptic
                    ? CopticColors.ivoryText
                    : (isDark
                        ? const Color(0xFFF1EDE5)
                        : const Color(0xFF764622)),
                elevation: isCoptic ? 0 : 2,
              ),
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isCoptic
                        ? const Color(0xD6140D07)
                        : const Color(0xFF764622),
                    borderRadius: BorderRadius.circular(16),
                    border: isCoptic
                        ? Border.all(
                            color: const Color(0x99E5B56A),
                            width: 1.2,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${(percentage * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isCoptic
                              ? CopticColors.brightGold
                              : const Color(0xFFFFF0D0),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$completed من $totalChapters إصحاح',
                        style: TextStyle(
                          color: isCoptic
                              ? CopticColors.ivoryText
                              : const Color(0xFFFFF0D0),
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: percentage,
                        minHeight: 8,
                        color: isCoptic
                            ? const Color(0xFFE5B56A)
                            : const Color.fromARGB(
                                255,
                                113,
                                254,
                                74,
                              ),
                        backgroundColor: isCoptic
                            ? const Color(0x33E5B56A)
                            : const Color(0xFFFFF0D0),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BookIntroCard(
                      bookName: widget.book.name,
                      initiallyExpanded: false,
                      collapsible: true,
                      onReadFullIntro: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChapterCommentaryScreen(
                              bookName: widget.book.name,
                              chapterNumber: 0,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CommentaryBookScreen(
                              book: widget.book,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isCoptic
                              ? const Color(0xD6140D07)
                              : (isDark
                                  ? const Color(0xFF252B30)
                                  : const Color(0xFFF3E4CA)),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCoptic
                                ? const Color(0x99E5B56A)
                                : (isDark
                                    ? const Color(0x445D8B87)
                                    : const Color(0x66764622)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_stories_rounded,
                              size: 20,
                              color: isCoptic
                                  ? CopticColors.brightGold
                                  : (isDark
                                      ? const Color(0xFFE78132)
                                      : const Color(0xFF764622)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'تفسير سفر ${widget.book.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: isCoptic
                                          ? CopticColors.ivoryText
                                          : (isDark
                                              ? const Color(0xFFF1EDE5)
                                              : const Color(0xFF764622)),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'القمص أنطونيوس فكري • القمص تادرس يعقوب',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isCoptic
                                          ? CopticColors.subGoldText
                                          : (isDark
                                              ? Colors.white70
                                              : const Color(0xFF8B6A3E)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.only(
                left: 12,
                right: 12,
                bottom: 24,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final chapter =
                        widget.book.availableChapters[index];

                    final isChapterCompleted =
                        AppData.isCompleted(
                      widget.book.name,
                      chapter,
                    );

                    final date = AppData.getChapterDate(
                      widget.book.name,
                      chapter,
                    );

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReadingScreen(
                              bookName: widget.book.name,
                              chapterNumber: chapter,
                            ),
                          ),
                        ).then((_) {
                          if (mounted) setState(() {});
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isCoptic
                              ? const Color(0xD6140D07)
                              : (isDark
                                  ? const Color(0xFF252B30)
                                  : const Color(0xFFD7B47A)),
                          borderRadius:
                              BorderRadius.circular(15),
                          border: Border.all(
                            color: isCoptic
                                ? const Color(0x99E5B56A)
                                : (isDark
                                    ? const Color(0xFF5E4128)
                                    : const Color(0xFF764622)),
                            width: isCoptic ? 1.2 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(12),
                                border: Border.all(
                                  color: isCoptic
                                      ? const Color(0x88E5B56A)
                                      : (isDark
                                          ? const Color(0xFF5E4128)
                                          : const Color(0xFF764622)),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withValues(alpha: 0.20),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(10.5),
                                child: Image.asset(
                                  _isNewTestament
                                      ? 'assets/images/chapter_cross.jpg'
                                      : 'assets/images/chapter_scroll.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الإصحاح $chapter',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                          FontWeight.bold,
                                      color: isCoptic
                                          ? CopticColors.ivoryText
                                          : (isDark
                                              ? const Color(0xFFF1EDE5)
                                              : const Color(0xFF764622)),
                                    ),
                                  ),
                                  if (date != null) ...[
                                    const SizedBox(
                                      height: 6,
                                    ),
                                    Text(
                                      _formatDate(date),
                                      style: TextStyle(
                                        color: isCoptic
                                            ? CopticColors.subGoldText
                                            : (isDark
                                                ? const Color(0xFFB0A89F)
                                                : const Color(0xFF5E4128)),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Checkbox(
                              value: isChapterCompleted,
                              activeColor: isCoptic
                                  ? const Color(0xFFD4AF37)
                                  : const Color.fromARGB(
                                      255,
                                      52,
                                      119,
                                      39,
                                    ),
                              checkColor: isCoptic
                                  ? const Color(0xFF140E0A)
                                  : Colors.white,
                              onChanged: (value) async {
                                await AppData.setCompleted(
                                  widget.book.name,
                                  chapter,
                                  value ?? false,
                                );

                                if (mounted) {
                                  setState(() {});
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount:
                      widget.book.availableChapters.length,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year - $hour:$minute';
  }
}