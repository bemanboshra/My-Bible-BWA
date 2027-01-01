import 'package:flutter/material.dart';

import '../data/bible_books.dart';
import '../data/canonical_books.dart';
import '../data/daily_verses_data.dart';
import '../models/bible_book.dart';
import '../services/app_data.dart';
import '../services/commentary_service.dart';
import '../widgets/book_card.dart';
import '../widgets/book_intro_card.dart';
import '../widgets/commentator_switcher.dart';
import '../widgets/coptic_glass.dart';
import '../widgets/verse_commentary_sheet.dart';
import 'chapter_commentary_screen.dart';
import 'settings_screen.dart';

class CommentaryScreen extends StatefulWidget {
  const CommentaryScreen({super.key});

  @override
  State<CommentaryScreen> createState() => _CommentaryScreenState();
}

class _CommentaryScreenState extends State<CommentaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _selectedFilter = 0; // 0: All, 1: OT, 2: NT, 3: Canonical
  late String _activeAuthor;

  static final List<BibleBook> _allBooks = [
    ...oldTestamentBooks,
    ...newTestamentBooks,
    ...canonicalBooks,
  ];

  @override
  void initState() {
    super.initState();
    _activeAuthor = AppData.activeCommentator;
    CommentaryService.getAllBookIntros();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalizeArabic(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .trim()
        .toLowerCase();
  }

  List<BibleBook> get _filteredBooks {
    List<BibleBook> source;
    switch (_selectedFilter) {
      case 1:
        source = oldTestamentBooks;
        break;
      case 2:
        source = newTestamentBooks;
        break;
      case 3:
        source = canonicalBooks;
        break;
      case 0:
      default:
        source = _allBooks;
        break;
    }

    if (_query.isEmpty) return source;
    final normQ = _normalizeArabic(_query);
    return source
        .where((b) => _normalizeArabic(b.name).contains(normQ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF3E2723));
    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF23292E) : const Color(0xFFF8F0E3));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final dailyVerse = DailyVersesData.getVerseForToday();
    final books = _filteredBooks;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: const Text(
              'تفسير الكتاب المقدس',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x99140D07)
                : (isDark
                    ? const Color(0xDD2C3338)
                    : const Color(0xFFA78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                    ? const Color(0xFFF1EDE5)
                    : const Color(0xFF764622)),
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'المفسر الافتراضي والإعدادات',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                  if (mounted) {
                    setState(() {
                      _activeAuthor = AppData.activeCommentator;
                    });
                  }
                },
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Daily Verse Commentary Shortcut Card
                      RepaintBoundary(
                        child: InkWell(
                          onTap: () {
                            showVerseCommentarySheet(
                              context,
                              bookName: dailyVerse.bookName,
                              chapterNumber: dailyVerse.chapterNumber,
                              initialVerses: [dailyVerse.verseNumber],
                              initialVerseText: dailyVerse.verse,
                            );
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.55),
                                width: 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x1E000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.wb_sunny_rounded,
                                      size: 18,
                                      color: accentColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'تفسير آية اليوم 🕊️',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: accentColor,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'اقرأ التفسير',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color: isCoptic
                                              ? const Color(0xFF1A0F07)
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '« ${dailyVerse.verse} »',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppData.getBibleTextStyle(
                                    fontSize: 15,
                                    height: 1.55,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dailyVerse.reference,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: accentColor.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Active Commentator Toggle
                      CommentatorSwitcher(
                        selectedAuthor: _activeAuthor,
                        onChanged: (id) async {
                          await AppData.setLastUsedCommentator(id);
                          if (mounted) {
                            setState(() {
                              _activeAuthor = id;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 10),

                      // Book search bar
                      TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _query = val),
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: 'ابحث باسم السفر (التكوين، متى، المزامير...)',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: textColor.withValues(alpha: 0.5),
                          ),
                          prefixIcon: Icon(Icons.search, color: accentColor),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    color: textColor.withValues(alpha: 0.6),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: cardBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                BorderSide(color: accentColor, width: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Filter chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip(0, 'الكل (76)', accentColor, textColor,
                                cardBg, borderColor),
                            const SizedBox(width: 8),
                            _filterChip(1, 'العهد القديم (39)', accentColor,
                                textColor, cardBg, borderColor),
                            const SizedBox(width: 8),
                            _filterChip(2, 'العهد الجديد (27)', accentColor,
                                textColor, cardBg, borderColor),
                            const SizedBox(width: 8),
                            _filterChip(3, 'القانونية الثانية (10)',
                                accentColor, textColor, cardBg, borderColor),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (books.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'لا يوجد سفر مطابق للبحث',
                      style: TextStyle(
                        fontSize: 15,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.15,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final book = books[index];
                        return RepaintBoundary(
                          child: buildBookCard(
                            context: context,
                            book: book,
                            borderColor: borderColor,
                            fallbackIconColor: accentColor,
                            fallbackTitleColor: textColor,
                            fallbackCountColor:
                                textColor.withValues(alpha: 0.72),
                            fallbackIcon: Icons.auto_stories,
                            onOpen: (_, b) => CommentaryBookScreen(
                              book: b,
                              initialAuthor: _activeAuthor,
                            ),
                          ),
                        );
                      },
                      childCount: books.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(
    int index,
    String label,
    Color accentColor,
    Color textColor,
    Color cardBg,
    Color borderColor,
  ) {
    final selected = _selectedFilter == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: selected
              ? (AppData.copticTheme ? const Color(0xFF1A0F07) : Colors.white)
              : textColor,
        ),
      ),
      selected: selected,
      onSelected: (_) => setState(() => _selectedFilter = index),
      selectedColor: accentColor,
      backgroundColor: cardBg,
      side: BorderSide(color: selected ? accentColor : borderColor),
      showCheckmark: false,
    );
  }
}

/// Shows the Book Introduction Card (author, date, purpose, key verse, outline)
/// and chapter list for any book inside the Commentary experience.
class CommentaryBookScreen extends StatefulWidget {
  final BibleBook book;
  final String? initialAuthor;

  const CommentaryBookScreen({
    super.key,
    required this.book,
    this.initialAuthor,
  });

  @override
  State<CommentaryBookScreen> createState() => _CommentaryBookScreenState();
}

class _CommentaryBookScreenState extends State<CommentaryBookScreen> {
  late String _author;

  @override
  void initState() {
    super.initState();
    final pref = widget.initialAuthor ?? AppData.activeCommentator;
    _author = CommentaryService.fallbackAuthorFor(pref, widget.book.name);
    // Warm up book gzip decode immediately so tapping chapter 1 is instant
    CommentaryService.loadBook(_author, widget.book.name);
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF3E2723));
    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF23292E) : const Color(0xFFF8F0E3));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final chapters = widget.book.availableChapters;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: Text(
              'تفسير سفر ${widget.book.name}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x99140D07)
                : (isDark
                    ? const Color(0xDD2C3338)
                    : const Color(0xFFA78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                    ? const Color(0xFFF1EDE5)
                    : const Color(0xFF764622)),
            elevation: 0,
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CommentatorSwitcher(
                        selectedAuthor: _author,
                        bookName: widget.book.name,
                        onChanged: (id) async {
                          await AppData.setLastUsedCommentator(id);
                          setState(() => _author = id);
                          CommentaryService.loadBook(id, widget.book.name);
                        },
                      ),
                      const SizedBox(height: 12),
                      BookIntroCard(
                        bookName: widget.book.name,
                        initiallyExpanded: true,
                        collapsible: true,
                        onReadFullIntro: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChapterCommentaryScreen(
                                bookName: widget.book.name,
                                chapterNumber: 0,
                                initialAuthor: _author,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'إصحاحات السفر (${chapters.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                          shadows: isCoptic
                              ? const [
                                  Shadow(
                                    color: Color(0xD9000000),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.55,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final ch = chapters[index];
                      return RepaintBoundary(
                        child: Material(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChapterCommentaryScreen(
                                    bookName: widget.book.name,
                                    chapterNumber: ch,
                                    initialAuthor: _author,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: borderColor),
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'إصحاح $ch',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: chapters.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

