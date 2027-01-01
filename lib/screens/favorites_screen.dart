import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:share_plus/share_plus.dart';

import '../services/app_data.dart';
import '../services/bible_text_service.dart';
import '../widgets/coptic_glass.dart';
import 'edit_meditation_screen.dart';
import 'reading_screen.dart';
import 'verse_image_maker_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final int initialTab;

  const FavoritesScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shareVerse(String book, int chapter, int verse, String text) {
    final shareText = '« $text »\n($book $chapter : $verse)\nعبر تطبيق My Bible 🕊️';
    Share.share(shareText);
  }

  void _copyVerse(String book, int chapter, int verse, String text) {
    Clipboard.setData(ClipboardData(text: '$book $chapter : $verse\n$text'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ الآية بنجاح 📋'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openImageMaker(String book, int chapter, int verse, String text) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerseImageMakerScreen(
          initialText: text,
          initialReference: '$book $chapter : $verse',
          initialBook: book,
          initialChapter: chapter,
        ),
      ),
    );
  }

  void _openMeditationEditor(String book, int chapter, int verse, String text) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMeditationScreen(
          initialVerse: text,
          initialReference: '$book $chapter : $verse',
          initialBook: book,
          initialChapter: chapter,
        ),
      ),
    );
  }

  void _openChapter(String book, int chapter, int verse) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingScreen(
          bookName: book,
          chapterNumber: chapter,
          initialVerse: verse,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _removeFavorite(String key) async {
    await AppData.removeFavorite(key);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إزالة الآية من المفضلة'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _removeHighlight(String book, int chapter, int verse) async {
    await AppData.removeHighlight(book, chapter, verse);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إزالة التلوين عن الآية'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final favCount = AppData.favoriteVerses.length;
    final highlightCount = AppData.highlightedVerses.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? Colors.transparent
              : (isDark ? const Color(0xFF171A1F) : const Color(0xFFF4EBDD)),
          appBar: AppBar(
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('المفضلة والآيات المحفوظة 🕊️'),
            ),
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
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: isCoptic
                  ? const Color(0xFFE5B56A)
                  : const Color(0xFFFFF0D0),
              indicatorWeight: 3,
              labelColor: isCoptic
                  ? const Color(0xFFFFF7E8)
                  : const Color(0xFFFFF0D0),
              unselectedLabelColor: isCoptic
                  ? CopticColors.subGoldText.withValues(alpha: 0.6)
                  : (isDark ? Colors.white60 : const Color(0xFFE0D4C3)),
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              tabs: [
                Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.favorite_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text('الآيات المفضلة ($favCount)'),
                      ],
                    ),
                  ),
                ),
                Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.border_color_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text('الآيات الملونة ($highlightCount)'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildFavoritesTab(isDark),
              _buildHighlightedTab(isDark),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // TAB 1: الآيات المفضلة
  // =========================================================
  Widget _buildFavoritesTab(bool isDark) {
    final list = AppData.favoriteVerses;

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 64,
                color: isDark ? Colors.white24 : Colors.brown.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'لا توجد آيات في المفضلة بعد',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'أثناء قراءة أي أصحاح، حدد أي آية واضغط على زر "المفضلة" لتظهر هنا مباشرة ❤️',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: isDark ? Colors.white60 : Colors.brown.shade400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isCoptic = AppData.copticTheme;

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final key = item['key'] as String;
        final book = item['book'] as String;
        final chapter = item['chapter'] as int;
        final verse = item['verse'] as int;
        final verseText = item['text'] as String;

        return _buildVerseCard(
          isDark: isDark,
          book: book,
          chapter: chapter,
          verse: verse,
          verseText: verseText,
          leadingBadge: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isCoptic
                  ? const Color(0x30E5B56A)
                  : const Color(0xFFE78132).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
              border: isCoptic
                  ? Border.all(color: const Color(0x88E5B56A))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 14,
                  color: isCoptic ? CopticColors.brightGold : const Color(0xFFE78132),
                ),
                const SizedBox(width: 6),
                Text(
                  '$book $chapter : $verse',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: isCoptic ? CopticColors.brightGold : const Color(0xFFE78132),
                  ),
                ),
              ],
            ),
          ),
          topTrailingButton: IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.favorite, color: Colors.redAccent, size: 22),
            tooltip: 'إزالة من المفضلة',
            onPressed: () => _removeFavorite(key),
          ),
        );
      },
    );
  }

  // =========================================================
  // TAB 2: الآيات الملونة بأقلام الفسفور
  // =========================================================
  Widget _buildHighlightedTab(bool isDark) {
    final isCoptic = AppData.copticTheme;
    final list = AppData.highlightedVerses;

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.border_color_outlined,
                size: 64,
                color: isDark ? Colors.white24 : Colors.brown.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'لا توجد آيات ملونة بعد',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'أثناء قراءة أي أصحاح، حدد أي آية واختر قلم التلوين المفضل لديك وستضاف هنا تلقائياً مع الاحتفاظ بلونها 🖍️',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: isDark ? Colors.white60 : Colors.brown.shade400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final book = item['book'] as String;
        final chapter = item['chapter'] as int;
        final verse = item['verse'] as int;
        var verseText = (item['text'] as String?) ?? '';

        // If text wasn't cached, retrieve it from service
        if (verseText.isEmpty) {
          final chVerses = BibleTextService.getChapterVerses(book, chapter);
          if (verse - 1 >= 0 && verse - 1 < chVerses.length) {
            verseText = chVerses[verse - 1];
            item['text'] = verseText;
          }
        }

        final colorVal = item['color'] as int? ?? 0xFFFFEB3B;
        final highlightColor = Color(colorVal);

        return _buildVerseCard(
          isDark: isDark,
          book: book,
          chapter: chapter,
          verse: verse,
          verseText: verseText,
          cardAccentColor: highlightColor,
          leadingBadge: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: highlightColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? Colors.white70 : Colors.black26,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: highlightColor.withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: highlightColor.withValues(alpha: isCoptic ? 0.35 : 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: highlightColor.withValues(alpha: isCoptic ? 0.8 : 0.5),
                  ),
                ),
                child: Text(
                  '$book $chapter : $verse',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: isCoptic
                        ? CopticColors.brightGold
                        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427)),
                  ),
                ),
              ),
            ],
          ),
          topTrailingButton: IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.format_color_reset, size: 20),
            color: isDark ? Colors.white60 : Colors.brown,
            tooltip: 'إزالة التلوين',
            onPressed: () => _removeHighlight(book, chapter, verse),
          ),
        );
      },
    );
  }

  // =========================================================
  // REUSABLE CARD WITH ALL CONNECTED FEATURES
  // =========================================================
  Widget _buildVerseCard({
    required bool isDark,
    required String book,
    required int chapter,
    required int verse,
    required String verseText,
    required Widget leadingBadge,
    required Widget topTrailingButton,
    Color? cardAccentColor,
  }) {
    final isCoptic = AppData.copticTheme;
    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3));
    final borderColor = cardAccentColor != null
        ? cardAccentColor.withValues(alpha: 0.6)
        : (isCoptic
            ? const Color(0x99E5B56A)
            : (isDark
                ? const Color.fromARGB(68, 122, 250, 239)
                : const Color(0x668B6A3E)));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final accentColor =
        isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: cardAccentColor != null ? 1.8 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            offset: Offset(0, 4),
            color: Color(0x18000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              leadingBadge,
              const Spacer(),
              topTrailingButton,
            ],
          ),
          const SizedBox(height: 10),

          // Verse Content
          Container(
            width: double.infinity,
            padding: cardAccentColor != null
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                : EdgeInsets.zero,
            decoration: cardAccentColor != null
                ? BoxDecoration(
                    color: cardAccentColor.withValues(
                      alpha: isDark ? 0.16 : 0.22,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cardAccentColor.withValues(alpha: 0.35),
                    ),
                  )
                : null,
            child: Text(
              verseText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: AppData.readingFontSize,
                height: 1.65,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Action Buttons: Connected across all app features!
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // 1. Add/Edit Meditation
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: accentColor,
                  side: BorderSide(color: accentColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.edit_note, size: 16),
                label: const Text(
                  'تأمل ✍️',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                onPressed: () =>
                    _openMeditationEditor(book, chapter, verse, verseText),
              ),

              // 2. Make Image / Story Card
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(
                    color: isCoptic
                        ? const Color(0x77E5B56A)
                        : (isDark ? Colors.white30 : const Color(0x668B6A3E)),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.image_outlined, size: 16),
                label: const Text(
                  'صورة 🖼️',
                  style: TextStyle(fontSize: 12),
                ),
                onPressed: () =>
                    _openImageMaker(book, chapter, verse, verseText),
              ),

              // 3. Open Chapter in ReadingScreen
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(
                    color: isCoptic
                        ? const Color(0x77E5B56A)
                        : (isDark ? Colors.white30 : const Color(0x668B6A3E)),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.menu_book, size: 15),
                label: const Text(
                  'الأصحاح',
                  style: TextStyle(fontSize: 12),
                ),
                onPressed: () => _openChapter(book, chapter, verse),
              ),

              // 4. Share
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: isCoptic
                      ? const Color(0x35E5B56A)
                      : const Color(0xCC6D4C41),
                  foregroundColor: isCoptic
                      ? CopticColors.brightGold
                      : const Color(0xFFFFF0D0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.share, size: 16),
                tooltip: 'مشاركة الآية',
                onPressed: () => _shareVerse(book, chapter, verse, verseText),
              ),

              // 5. Copy
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: isCoptic
                      ? const Color(0x25E5B56A)
                      : (isDark
                          ? const Color(0x33FFFFFF)
                          : const Color(0x228B6A3E)),
                  foregroundColor: textColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.copy, size: 16),
                tooltip: 'نسخ الآية',
                onPressed: () => _copyVerse(book, chapter, verse, verseText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
