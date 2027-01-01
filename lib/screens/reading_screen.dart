import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, SystemUiOverlayStyle;
import 'package:share_plus/share_plus.dart';

import '../data/bible_books.dart';
import '../data/bible_pharmacy_data.dart';
import '../data/canonical_books.dart';
import '../models/pharmacy_category.dart';
import '../services/app_data.dart';
import '../services/bible_text_service.dart';
import '../widgets/coptic_glass.dart';
import '../widgets/add_feeling_sheet.dart';
import '../widgets/add_to_pharmacy_sheet.dart';
import '../widgets/home_widgets.dart';
import '../widgets/verse_commentary_sheet.dart';
import 'bible_pharmacy_screen.dart';
import 'chapter_commentary_screen.dart';
import 'edit_meditation_screen.dart';
import 'meditations_screen.dart';
import 'verse_image_maker_screen.dart';

class _HighlighterColor {
  final String name;
  final Color dotColor;
  final int highlightValue;

  const _HighlighterColor({
    required this.name,
    required this.dotColor,
    required this.highlightValue,
  });
}

const List<_HighlighterColor> _highlighterColors = [
  _HighlighterColor(
    name: 'أصفر فسفوري',
    dotColor: Color(0xFFFFEB3B),
    highlightValue: 0x66FFEB3B,
  ),
  _HighlighterColor(
    name: 'أخضر فسفوري',
    dotColor: Color(0xFF00E676),
    highlightValue: 0x6600E676,
  ),
  _HighlighterColor(
    name: 'وردي فسفوري',
    dotColor: Color(0xFFFF4081),
    highlightValue: 0x66FF4081,
  ),
  _HighlighterColor(
    name: 'برتقالي فسفوري',
    dotColor: Color(0xFFFF9100),
    highlightValue: 0x66FF9100,
  ),
  _HighlighterColor(
    name: 'سماوي فسفوري',
    dotColor: Color(0xFF40C4FF),
    highlightValue: 0x6640C4FF,
  ),
];

class ReadingScreen extends StatefulWidget {
  final String bookName;
  final int chapterNumber;
  final int? initialVerse;

  const ReadingScreen({
    super.key,
    required this.bookName,
    required this.chapterNumber,
    this.initialVerse,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

// =====================================================
// READING SCREEN
// =====================================================

class _VerseSpanRange {
  final int verse;
  final int start;
  final int end;

  const _VerseSpanRange({
    required this.verse,
    required this.start,
    required this.end,
  });
}

class _ReadingScreenState extends State<ReadingScreen> {
  List<String> verses = [];
  String? chapterTitle;

  bool isLoading = true;
  bool selectionMode = false;
  bool _atBottom = false;

  final Set<int> selectedVerses = {};

  final ScrollController _scrollController = ScrollController();

  final Map<int, GlobalKey> _verseKeys = {};
  int? _highlightedTargetVerse;

  final GlobalKey _connectedRichTextKey = GlobalKey();
  final List<_VerseSpanRange> _connectedVerseRanges = [];

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    _loadVerses();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    final atBottom = position.maxScrollExtent <= 8 ||
        (_atBottom
            ? position.pixels >= position.maxScrollExtent - 48
            : position.pixels >= position.maxScrollExtent - 24);

    if (atBottom != _atBottom && mounted) {
      setState(() => _atBottom = atBottom);
    }
  }

  Future<void> _loadVerses() async {
    await BibleTextService.loadBibleData();

    if (!mounted) return;

    final loaded = BibleTextService.getChapterVerses(
      widget.bookName,
      widget.chapterNumber,
    );
    final loadedTitle = BibleTextService.getChapterTitle(
      widget.bookName,
      widget.chapterNumber,
    );

    _verseKeys.clear();
    for (int i = 1; i <= loaded.length; i++) {
      _verseKeys[i] = GlobalKey();
    }

    setState(() {
      verses = loaded;
      chapterTitle = loadedTitle;
      isLoading = false;
    });

    await AppData.saveLastReading(
      widget.bookName,
      widget.chapterNumber,
      verse: widget.initialVerse,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final target = widget.initialVerse;
      if (target != null && target > 0 && target <= loaded.length) {
        await _scrollToTargetVerse(target);
      }
      _onScroll();
    });
  }

  Future<void> _scrollToTargetVerse(int target) async {
    if (!mounted || target <= 0 || target > verses.length) return;

    if (AppData.connectedTextMode) {
      if (_scrollController.hasClients) {
        final max = _scrollController.position.maxScrollExtent;
        final fraction = (target - 1) / (verses.isEmpty ? 1 : verses.length);
        _scrollController.animateTo(
          max * fraction,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      }
      if (mounted) {
        setState(() {
          _highlightedTargetVerse = target;
        });
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && _highlightedTargetVerse == target) {
            setState(() {
              _highlightedTargetVerse = null;
            });
          }
        });
      }
      return;
    }

    for (int pass = 0; pass < 6; pass++) {
      if (!mounted) return;
      final targetKey = _verseKeys[target];
      if (targetKey?.currentContext != null) {
        await Scrollable.ensureVisible(
          targetKey!.currentContext!,
          alignment: 0.0,
          duration: pass == 0
              ? const Duration(milliseconds: 320)
              : const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
        );
        break;
      }

      if (_scrollController.hasClients) {
        double estimatedOffset = 50.0;
        for (int i = 0; i < target - 1; i++) {
          final len = verses[i].length;
          final lines = (len / 25).ceil().clamp(1, 15);
          estimatedOffset +=
              (lines * AppData.readingFontSize * AppData.readingLineHeight) +
              26.0;
        }
        _scrollController.jumpTo(
          estimatedOffset.clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          ),
        );
      }
      await Future.delayed(const Duration(milliseconds: 40));
    }

    if (mounted) {
      setState(() {
        _highlightedTargetVerse = target;
      });
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && _highlightedTargetVerse == target) {
          setState(() {
            _highlightedTargetVerse = null;
          });
        }
      });
    }
  }

  void _startSelection(int verse) {
    setState(() {
      selectionMode = true;

      selectedVerses
        ..clear()
        ..add(verse);
    });
  }

  void _toggleSelection(int verse) {
    setState(() {
      if (selectedVerses.contains(verse)) {
        selectedVerses.remove(verse);
      } else {
        selectedVerses.add(verse);
      }

      if (selectedVerses.isEmpty) {
        selectionMode = false;
      }
    });
  }

  String _selectedText() {
    final nums = selectedVerses.toList()..sort();

    return nums.map((n) => '$n ${verses[n - 1]}').join('\n');
  }

  Future<void> _copySelected() async {
    if (selectedVerses.isEmpty) return;

    final nums = selectedVerses.toList()..sort();

    final buffer = StringBuffer();

    buffer.writeln('${widget.bookName} ${widget.chapterNumber}');

    for (final n in nums) {
      buffer.writeln('$n ${verses[n - 1]}');
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ الآيات المحددة')));
  }

  Future<void> _shareSelected() async {
    if (selectedVerses.isEmpty) return;

    final selectedText = _selectedText();

    final shareText =
        '${widget.bookName} ${widget.chapterNumber}\n$selectedText';

    await Share.share(shareText);
  }

  Future<void> _favoriteSelected() async {
    final nums = selectedVerses.toList()..sort();

    for (final n in nums) {
      await AppData.toggleFavorite(
        book: widget.bookName,
        chapter: widget.chapterNumber,
        verse: n,
        text: verses[n - 1],
      );
    }

    if (!mounted) return;

    setState(() {
      selectedVerses.clear();
      selectionMode = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تمت الإضافة إلى المفضلة ❤️')));
  }

  void _cancelSelection() {
    setState(() {
      selectedVerses.clear();
      selectionMode = false;
    });
  }

  Future<void> _applyHighlight(int? colorValue) async {
    if (selectedVerses.isEmpty) return;

    final Map<int, String> verseTexts = {
      for (final n in selectedVerses)
        if (n - 1 >= 0 && n - 1 < verses.length) n: verses[n - 1],
    };

    await AppData.setMultipleHighlights(
      widget.bookName,
      widget.chapterNumber,
      selectedVerses,
      colorValue,
      verseTexts: verseTexts,
    );

    if (!mounted) return;

    setState(() {
      selectedVerses.clear();
      selectionMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          colorValue != null
              ? 'تم تلوين الآيات وحفظها في الآيات الملونة ✨'
              : 'تمت إزالة التلوين',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openVerseImageMaker() {
    if (selectedVerses.isEmpty) return;

    final nums = selectedVerses.toList()..sort();
    final text = nums.map((n) => verses[n - 1]).join(' ');
    final ref =
        '${widget.bookName} ${widget.chapterNumber} : ${nums.first}${nums.length > 1 ? ' - ${nums.last}' : ''}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerseImageMakerScreen(
          initialText: text,
          initialReference: ref,
          initialBook: widget.bookName,
          initialChapter: widget.chapterNumber,
        ),
      ),
    );
  }

  void _openVerseCommentary() {
    if (selectedVerses.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChapterCommentaryScreen(
            bookName: widget.bookName,
            chapterNumber: widget.chapterNumber,
            showOpenBibleButton: false,
          ),
        ),
      );
      return;
    }

    final nums = selectedVerses.toList()..sort();
    _openVerseCommentaryFor(nums);
  }

  void _openVerseCommentaryFor(List<int> verseNums) {
    final nums = verseNums.toList()..sort();
    final text = nums
        .where((n) => n >= 1 && n <= verses.length)
        .map((n) => verses[n - 1])
        .join(' ');
    if (mounted) {
      setState(() {
        selectedVerses.clear();
        selectionMode = false;
      });
    }
    showVerseCommentarySheet(
      context,
      bookName: widget.bookName,
      chapterNumber: widget.chapterNumber,
      initialVerses: nums,
      initialVerseText: text,
    );
  }

  void _openMeditation() {
    if (selectedVerses.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MeditationsScreen()),
      );
      return;
    }

    final nums = selectedVerses.toList()..sort();
    final text = nums.map((n) => verses[n - 1]).join(' ');
    final ref =
        '${widget.bookName} ${widget.chapterNumber} : ${nums.first}${nums.length > 1 ? ' - ${nums.last}' : ''}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMeditationScreen(
          initialVerse: text,
          initialReference: ref,
          initialBook: widget.bookName,
          initialChapter: widget.chapterNumber,
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          selectedVerses.clear();
          selectionMode = false;
        });
      }
    });
  }

  void _openPharmacy() {
    if (selectedVerses.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BiblePharmacyScreen()),
      );
      return;
    }

    final nums = selectedVerses.toList()..sort();
    final verseText = nums.map((n) => verses[n - 1]).join(' ');
    final reference =
        '${widget.bookName} ${widget.chapterNumber} : ${nums.first}${nums.length > 1 ? ' - ${nums.last}' : ''}';

    _showAddToPharmacySheet(verseText, reference);
  }

  void _showAddToPharmacySheet(String verseText, String reference) {
    if (mounted) {
      setState(() {
        selectedVerses.clear();
        selectionMode = false;
      });
    }
    showAddToPharmacySheet(
      context,
      verseText: verseText,
      reference: reference,
      bookName: widget.bookName,
      chapterNumber: widget.chapterNumber,
    );
  }

  Color _getReadingBackgroundColor() {
    if (AppData.copticTheme) {
      switch (AppData.readingTheme) {
        case 'amoled_black':
          return const Color(0xFF000000);
        case 'pure_white':
          return const Color(0xFFFFFFFF);
        case 'warm_beige':
          return const Color(0xFFF4EBDD);
        case 'cream_brown':
          return const Color(0xFFFBF8F2);
        case 'app_dark':
        default:
          return const Color(0xEE140E0A);
      }
    }
    switch (AppData.readingTheme) {
      case 'amoled_black':
        return const Color(0xFF000000);
      case 'pure_white':
        return const Color(0xFFFFFFFF);
      case 'warm_beige':
        return const Color(0xFFF4EBDD);
      case 'cream_brown':
        return const Color(0xFFFBF8F2);
      case 'app_dark':
      default:
        return const Color(0xFF171A1F);
    }
  }

  Color _getReadingTextColor() {
    if (AppData.copticTheme) {
      switch (AppData.readingTheme) {
        case 'amoled_black':
          return const Color(0xFFFFFFFF);
        case 'pure_white':
          return const Color(0xFF111111);
        case 'warm_beige':
          return const Color(0xFF3E2723);
        case 'cream_brown':
          return const Color(0xFF4A3427);
        case 'app_dark':
        default:
          return CopticColors.ivoryText;
      }
    }
    switch (AppData.readingTheme) {
      case 'amoled_black':
        return const Color(0xFFFFFFFF);
      case 'pure_white':
        return const Color(0xFF111111);
      case 'warm_beige':
        return const Color(0xFF3E2723);
      case 'cream_brown':
        return const Color(0xFF4A3427);
      case 'app_dark':
      default:
        return const Color(0xFFF1EDE5);
    }
  }

  bool _isReadingThemeDark() {
    return AppData.readingTheme == 'app_dark' ||
        AppData.readingTheme == 'amoled_black';
  }

  void _openReadingSettingsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isCoptic = AppData.copticTheme;
            final dark = AppData.darkMode;
            final bg = isCoptic
                ? const Color(0xFA140D07)
                : (dark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
            final sheetTextColor = isCoptic
                ? CopticColors.ivoryText
                : (dark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
            final accentColor = isCoptic
                ? CopticColors.brightGold
                : const Color(0xFFE78132);
            final borderColor = isCoptic
                ? const Color(0x99E5B56A)
                : (dark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

            final readingThemes = [
              {
                'id': 'app_dark',
                'title': 'داكن التطبيق',
                'bg': const Color(0xFF171A1F),
                'text': const Color(0xFFF1EDE5),
                'border': const Color(0xFF3A424C),
              },
              {
                'id': 'amoled_black',
                'title': 'أسود AMOLED',
                'bg': const Color(0xFF000000),
                'text': const Color(0xFFFFFFFF),
                'border': const Color(0xFF333333),
              },
              {
                'id': 'pure_white',
                'title': 'أبيض ناصع',
                'bg': const Color(0xFFFFFFFF),
                'text': const Color(0xFF111111),
                'border': const Color(0xFFCCCCCC),
              },
              {
                'id': 'warm_beige',
                'title': 'بيج تراثي',
                'bg': const Color(0xFFF4EBDD),
                'text': const Color(0xFF3E2723),
                'border': const Color(0xFFD4C3A3),
              },
              {
                'id': 'cream_brown',
                'title': 'أبيض كريمي',
                'bg': const Color(0xFFFBF8F2),
                'text': const Color(0xFF4A3427),
                'border': const Color(0xFFE0D5C1),
              },
            ];

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(color: borderColor),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            color: accentColor,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'إعدادات القراءة',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: sheetTextColor,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: isCoptic
                                  ? CopticColors.ivoryText
                                  : sheetTextColor,
                            ),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      Divider(
                        color: isCoptic
                            ? const Color(0x33E5B56A)
                            : borderColor.withValues(alpha: 0.35),
                      ),

                      // 1. Reading Theme Selection (خلفية شاشة القراءة وألوانها)
                      Text(
                        'سمة وألوان شاشة القراءة:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: sheetTextColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: readingThemes.map((theme) {
                            final isSelected =
                                AppData.readingTheme == theme['id'];
                            final themeBg = theme['bg'] as Color;
                            final themeText = theme['text'] as Color;
                            final themeBorder = theme['border'] as Color;

                            return GestureDetector(
                              onTap: () {
                                AppData.setReadingTheme(theme['id'] as String);
                                setSheetState(() {});
                                setState(() {});
                              },
                              child: Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: themeBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? accentColor
                                        : themeBorder,
                                    width: isSelected ? 2.2 : 1.0,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: accentColor.withValues(
                                              alpha: 0.35,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'آية',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: themeText,
                                          ),
                                        ),
                                        if (isSelected) ...[
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 14,
                                            color: accentColor,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      theme['title'] as String,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: themeText.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 2. Font Size adjustment
                      Row(
                        children: [
                          Icon(Icons.format_size, size: 20, color: accentColor),
                          const SizedBox(width: 8),
                          Text(
                            'حجم الخط (${AppData.readingFontSize.toInt()} pt):',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: sheetTextColor,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Text(
                              'A-',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isCoptic
                                    ? CopticColors.brightGold
                                    : sheetTextColor,
                              ),
                            ),
                            onPressed: () {
                              if (AppData.readingFontSize > 15) {
                                final newSize = AppData.readingFontSize - 1;
                                AppData.setFontSize(newSize);
                                setSheetState(() {});
                                setState(() {});
                              }
                            },
                          ),
                          IconButton(
                            icon: Text(
                              'A+',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isCoptic
                                    ? CopticColors.brightGold
                                    : sheetTextColor,
                              ),
                            ),
                            onPressed: () {
                              if (AppData.readingFontSize < 34) {
                                final newSize = AppData.readingFontSize + 1;
                                AppData.setFontSize(newSize);
                                setSheetState(() {});
                                setState(() {});
                              }
                            },
                          ),
                        ],
                      ),
                      Slider(
                        value: AppData.readingFontSize,
                        min: 15,
                        max: 34,
                        divisions: 19,
                        activeColor: accentColor,
                        onChanged: (val) {
                          AppData.setFontSize(val);
                          setSheetState(() {});
                          setState(() {});
                        },
                      ),

                      // 3. Word Spacing adjustment
                      Row(
                        children: [
                          Icon(
                            Icons.space_bar_rounded,
                            size: 20,
                            color: accentColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'تباعد الكلمات (${AppData.readingWordSpacing.toStringAsFixed(1)}):',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: sheetTextColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: AppData.readingWordSpacing,
                        min: 0.0,
                        max: 10.0,
                        divisions: 20,
                        activeColor: accentColor,
                        onChanged: (val) {
                          AppData.setWordSpacing(val);
                          setSheetState(() {});
                          setState(() {});
                        },
                      ),

                      // 4. Line Height adjustment
                      Row(
                        children: [
                          Icon(
                            Icons.format_line_spacing,
                            size: 20,
                            color: accentColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ارتفاع الأسطر (${AppData.readingLineHeight.toStringAsFixed(2)}):',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: sheetTextColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: AppData.readingLineHeight,
                        min: 1.6,
                        max: 2.8,
                        divisions: 24,
                        activeColor: accentColor,
                        onChanged: (val) {
                          AppData.setLineHeight(val);
                          setSheetState(() {});
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 6),

                      // Live preview of active theme & typography
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _getReadingBackgroundColor(),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCoptic
                                ? const Color(0x77E5B56A)
                                : (dark
                                      ? const Color(0x33FFFFFF)
                                      : const Color(0x22000000)),
                          ),
                        ),
                        child: Text(
                          'فَتِّشُوا الْكُتُبَ لأَنَّكُمْ تَظُنُّونَ أَنَّ لَكُمْ فِيهَا حَيَاةً أَبَدِيَّةً',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppData.readingFontSize,
                            color: _getReadingTextColor(),
                            height: AppData.readingLineHeight,
                            wordSpacing: AppData.readingWordSpacing,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: accentColor,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'تفسير الإصحاح بالكامل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: sheetTextColor,
                            fontSize: 14.5,
                          ),
                        ),
                        subtitle: Text(
                          'القمص أنطونيوس فكري والقمص تادرس يعقوب',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: sheetTextColor.withValues(alpha: 0.7),
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: accentColor,
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChapterCommentaryScreen(
                                bookName: widget.bookName,
                                chapterNumber: widget.chapterNumber,
                                showOpenBibleButton: false,
                              ),
                            ),
                          );
                        },
                      ),

                      Divider(
                        height: 12,
                        color: borderColor.withValues(alpha: 0.35),
                      ),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: accentColor,
                        title: Text(
                          'وضع النص المتصل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: sheetTextColor,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          AppData.connectedTextMode
                              ? 'عرض كنص متصل ومستمر'
                              : 'عرض كآيات منفصلة مرقمة',
                          style: TextStyle(
                            fontSize: 12,
                            color: sheetTextColor.withValues(alpha: 0.6),
                          ),
                        ),
                        value: AppData.connectedTextMode,
                        onChanged: (val) {
                          AppData.setConnectedTextMode(val);
                          setSheetState(() {});
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _markCompleted(bool value) async {
    await AppData.setCompleted(widget.bookName, widget.chapterNumber, value);

    if (mounted) setState(() {});
  }

  int? _findConnectedVerseByOffset(int offset) {
    for (final r in _connectedVerseRanges) {
      if (offset >= r.start && offset < r.end) {
        return r.verse;
      }
    }
    if (_connectedVerseRanges.isNotEmpty) {
      if (offset >= _connectedVerseRanges.last.end) {
        return _connectedVerseRanges.last.verse;
      }
      if (offset < _connectedVerseRanges.first.start) {
        return _connectedVerseRanges.first.verse;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _getReadingBackgroundColor();
    final textColor = _getReadingTextColor();
    final isDark = _isReadingThemeDark();
    final isCoptic = AppData.copticTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: bgColor,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: CopticBackground(
          child: Scaffold(
            backgroundColor: bgColor,
            body: SafeArea(
              bottom: false,
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: isDark
                            ? const Color(0xFFE78132)
                            : const Color(0xFF764622),
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              // 1. Reading Content
                              verses.isEmpty
                                  ? Center(
                                      child: Text(
                                        'جاري إضافة النص قريباً...',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    )
                                  : (AppData.connectedTextMode
                                        ? _connectedText(textColor)
                                        : _separateVerses(textColor)),

                              // 2. Settings Button always above completion rectangle / navigation bar
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                                bottom:
                                    (_atBottom
                                        ? (MediaQuery.of(
                                                context,
                                              ).padding.bottom +
                                              130.0)
                                        : (MediaQuery.of(
                                                context,
                                              ).padding.bottom +
                                              14.0)) +
                                    (!AppData.connectedTextMode && selectionMode
                                        ? 88.0
                                        : 0.0),
                                left: 14,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _openReadingSettingsSheet,
                                    borderRadius: BorderRadius.circular(22),
                                    child: Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? (isCoptic
                                                  ? const Color(0xEE1A1008)
                                                  : const Color(0xEE20242A))
                                            : const Color(0xF2FFF8EA),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isCoptic
                                              ? const Color(0x99E5B56A)
                                              : (isDark
                                                    ? const Color(0x445D8B87)
                                                    : const Color(0x668B6A3E)),
                                          width: 1.0,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x33000000),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.tune_rounded,
                                        size: 20,
                                        color: isCoptic
                                            ? CopticColors.brightGold
                                            : (isDark
                                                  ? const Color(0xFFE78132)
                                                  : const Color(0xFF764622)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // 3. Completion Bar (Overlay at bottom)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  ignoring: !_atBottom,
                                  child: _completionBar(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (AppData.connectedTextMode && selectionMode)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: _selectionToolbar(),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chapterHeader(Color textColor) {
    final title = chapterTitle;
    final isCoptic = AppData.copticTheme;
    final isDark = _isReadingThemeDark();

    final titleColor = isCoptic && isDark
        ? CopticColors.subGoldText
        : textColor.withValues(alpha: 0.82);
    final boxBg = isCoptic && isDark
        ? const Color(0x22E5B56A)
        : (isDark ? const Color(0x14FFFFFF) : const Color(0x12764622));
    final boxBorder = isCoptic && isDark
        ? const Color(0x55E5B56A)
        : (isDark ? const Color(0x2EFFFFFF) : const Color(0x338B6A3E));

    return Padding(
      padding: EdgeInsets.only(top: 14, bottom: title == null ? 20 : 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.bookName} ${widget.chapterNumber}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppData.readingFontSize * 1.35,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: textColor,
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: boxBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: boxBorder, width: 0.9),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                textScaler: TextScaler.noScaling,
                style: AppData.getBibleTextStyle(
                  fontSize: (AppData.readingFontSize * 0.88).clamp(13.0, 26.0),
                  height: 1.55,
                  color: titleColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _separateVerses(Color textColor) {
    final lastSelected = selectedVerses.isEmpty
        ? -1
        : (selectedVerses.toList()..sort()).last;

    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      trackVisibility: false,
      interactive: true,
      thickness: 3,
      radius: const Radius.circular(10),
      child: ListView.builder(
        controller: _scrollController,
        cacheExtent: 35000.0,
        padding: const EdgeInsets.only(left: 8, right: 8, top: 4, bottom: 140),
        itemCount: verses.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _chapterHeader(textColor);
          }

          final verseIndex = index - 1;
          final n = index;
          final selected = selectedVerses.contains(n);
          final highlight = AppData.getHighlight(
            widget.bookName,
            widget.chapterNumber,
            n,
          );
          final favorite = AppData.isFavorite(
            widget.bookName,
            widget.chapterNumber,
            n,
          );

          final isTargetVerse = _highlightedTargetVerse == n;

          Color bgColor = Colors.transparent;
          if (selected) {
            bgColor = const Color(0x33764C41);
          } else if (isTargetVerse) {
            bgColor = const Color(0x44E78132);
          } else if (highlight != null) {
            bgColor = Color(highlight);
          }

          final key = _verseKeys.putIfAbsent(n, () => GlobalKey());

          return Column(
            key: key,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onLongPress: () => _startSelection(n),
                onDoubleTap: selectionMode
                    ? null
                    : () => _openVerseCommentaryFor([n]),
                onTap: selectionMode
                    ? () => _toggleSelection(n)
                    : () => AppData.saveLastReading(
                        widget.bookName,
                        widget.chapterNumber,
                        verse: n,
                      ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: isTargetVerse
                      ? const EdgeInsets.symmetric(horizontal: 4, vertical: 3)
                      : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(6),
                    border: isTargetVerse
                        ? Border.all(color: const Color(0xFFE78132), width: 1.2)
                        : null,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$n   ',
                          style: AppData.getBibleTextStyle(
                            fontSize: AppData.readingFontSize,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        TextSpan(
                          text: verses[verseIndex],
                          style: AppData.getBibleTextStyle(
                            fontSize: AppData.readingFontSize,
                            height: AppData.readingLineHeight,
                            wordSpacing: AppData.readingWordSpacing,
                            color: textColor,
                          ),
                        ),
                        if (favorite)
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.favorite,
                                size: 15,
                                color: Color(0xFFE53935),
                              ),
                            ),
                          ),
                      ],
                    ),
                    textScaler: TextScaler.noScaling,
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
              if (selectionMode && lastSelected == n)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _selectionToolbar(),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _selectionToolbar() {
    final isCoptic = AppData.copticTheme;
    final isDark = _isReadingThemeDark();
    final bg = isCoptic
        ? const Color(0xFA140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));
    final accentColor = isCoptic
        ? CopticColors.brightGold
        : const Color(0xFFE78132);
    final tbTextColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? Colors.white : const Color(0xFF252B30));

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0, -0.08),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: Container(
        key: ValueKey(selectedVerses.join(',')),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: const [
            BoxShadow(
              blurRadius: 14,
              offset: Offset(0, 4),
              color: Color(0x2A000000),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row 1: Fluorescent Highlighter Pens
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'تلوين:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ..._highlighterColors.map((h) {
                    return GestureDetector(
                      onTap: () => _applyHighlight(h.highlightValue),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: h.dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: h.dotColor.withValues(alpha: 0.5),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 4),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'إزالة التلوين',
                    icon: Icon(
                      Icons.format_color_reset,
                      size: 18,
                      color: isCoptic ? CopticColors.ivoryText : null,
                    ),
                    onPressed: () => _applyHighlight(null),
                  ),
                ],
              ),
            ),

            Divider(
              height: 12,
              color: isCoptic ? const Color(0x33E5B56A) : null,
            ),

            // Row 2: Features & Actions
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _toolbarButton(
                    'تفسير',
                    Icons.menu_book_rounded,
                    _openVerseCommentary,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'صنع صورة',
                    Icons.image_outlined,
                    _openVerseImageMaker,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'تأمل',
                    Icons.auto_stories,
                    _openMeditation,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'صيدلية',
                    null,
                    _openPharmacy,
                    customIcon: VectorCrossIcon(size: 18, color: accentColor),
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'نسخ',
                    Icons.copy,
                    _copySelected,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'المفضلة',
                    Icons.favorite,
                    _favoriteSelected,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'مشاركة',
                    Icons.share,
                    _shareSelected,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    'إلغاء',
                    Icons.close,
                    _cancelSelection,
                    isCoptic: isCoptic,
                    accentColor: accentColor,
                    textColor: tbTextColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolbarButton(
    String label,
    IconData? icon,
    VoidCallback onTap, {
    Widget? customIcon,
    bool isCoptic = false,
    Color accentColor = const Color(0xFFE78132),
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            customIcon ??
                Icon(icon ?? Icons.star, size: 18, color: accentColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // CONNECTED TEXT
  // =====================================================

  Widget _connectedText(Color textColor) {
    final isCoptic = AppData.copticTheme;
    final isDark = _isReadingThemeDark();
    final spans = <InlineSpan>[];
    _connectedVerseRanges.clear();

    int currentOffset = 0;
    for (int i = 0; i < verses.length; i++) {
      final n = i + 1;
      final selected = selectedVerses.contains(n);
      final highlight = AppData.getHighlight(
        widget.bookName,
        widget.chapterNumber,
        n,
      );
      final isTargetVerse = _highlightedTargetVerse == n;

      Color bg = Colors.transparent;
      if (selected) {
        bg = isCoptic
            ? const Color(0x66E5B56A)
            : const Color.fromARGB(68, 233, 187, 176);
      } else if (isTargetVerse) {
        bg = const Color(0x44E78132);
      } else if (highlight != null) {
        bg = Color(highlight);
      }

      final verseNumText = '$n ';
      final verseContentText = '${verses[i]}  ';
      final totalVerseLen = verseNumText.length + verseContentText.length;

      _connectedVerseRanges.add(
        _VerseSpanRange(
          verse: n,
          start: currentOffset,
          end: currentOffset + totalVerseLen,
        ),
      );
      currentOffset += totalVerseLen;

      spans.add(
        TextSpan(
          style: AppData.getBibleTextStyle(
            fontSize: AppData.readingFontSize,
            fontWeight: FontWeight.normal,
            height: AppData.readingLineHeight,
            wordSpacing: AppData.readingWordSpacing,
            color: textColor,
          ).copyWith(backgroundColor: bg),
          children: [
            TextSpan(
              text: verseNumText,
              style: TextStyle(
                fontSize: AppData.readingFontSize * 0.85,
                fontWeight: FontWeight.bold,
                color: isCoptic
                    ? CopticColors.brightGold
                    : (isDark
                          ? const Color(0xFFE78132)
                          : const Color(0xFF8B4513)),
              ),
            ),
            TextSpan(text: verseContentText),
          ],
        ),
      );
    }

    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      trackVisibility: false,
      interactive: true,
      thickness: 3,
      radius: const Radius.circular(10),
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.only(left: 8, right: 8, top: 4, bottom: 140),
        children: [
          _chapterHeader(textColor),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final renderBox =
                  _connectedRichTextKey.currentContext?.findRenderObject()
                      as RenderParagraph?;
              if (renderBox == null) return;
              final localPos = renderBox.globalToLocal(details.globalPosition);
              final textPosition = renderBox.getPositionForOffset(localPos);
              final tappedVerse = _findConnectedVerseByOffset(
                textPosition.offset,
              );
              if (tappedVerse != null) {
                if (selectionMode) {
                  _toggleSelection(tappedVerse);
                } else {
                  AppData.saveLastReading(
                    widget.bookName,
                    widget.chapterNumber,
                    verse: tappedVerse,
                  );
                  _startSelection(tappedVerse);
                }
              }
            },
            onLongPressStart: (details) {
              final renderBox =
                  _connectedRichTextKey.currentContext?.findRenderObject()
                      as RenderParagraph?;
              if (renderBox == null) return;
              final localPos = renderBox.globalToLocal(details.globalPosition);
              final textPosition = renderBox.getPositionForOffset(localPos);
              final tappedVerse = _findConnectedVerseByOffset(
                textPosition.offset,
              );
              if (tappedVerse != null) {
                _startSelection(tappedVerse);
              }
            },
            child: RichText(
              key: _connectedRichTextKey,
              textAlign: TextAlign.justify,
              textDirection: TextDirection.rtl,
              textScaler: TextScaler.noScaling,
              text: TextSpan(children: spans),
            ),
          ),
        ],
      ),
    );
  }

  int _getTotalChapters() {
    for (final b in oldTestamentBooks) {
      if (b.name == widget.bookName) return b.availableChapters.length;
    }
    for (final b in newTestamentBooks) {
      if (b.name == widget.bookName) return b.availableChapters.length;
    }
    for (final b in canonicalBooks) {
      if (b.name == widget.bookName) return b.availableChapters.length;
    }
    return 1;
  }

  void _goToPreviousChapter() {
    if (widget.chapterNumber > 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReadingScreen(
            bookName: widget.bookName,
            chapterNumber: widget.chapterNumber - 1,
          ),
        ),
      );
    }
  }

  void _goToNextChapter() {
    final total = _getTotalChapters();
    if (widget.chapterNumber < total) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReadingScreen(
            bookName: widget.bookName,
            chapterNumber: widget.chapterNumber + 1,
          ),
        ),
      );
    }
  }

  Widget _completionBar(bool dark) {
    final isCoptic = AppData.copticTheme;
    final completed = AppData.isCompleted(
      widget.bookName,
      widget.chapterNumber,
    );

    final totalChapters = _getTotalChapters();
    final hasPrevious = widget.chapterNumber > 1;
    final hasNext = widget.chapterNumber < totalChapters;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: !_atBottom
          ? const SizedBox(key: ValueKey('hidden'), height: 0)
          : SafeArea(
              key: const ValueKey('visible'),
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isCoptic
                      ? const Color(0xEE1A1008)
                      : (dark
                            ? const Color(0xEE20242A)
                            : const Color(0xF2FFF8EA)),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isCoptic
                        ? const Color(0x77E5B56A)
                        : (dark
                              ? const Color(0x445D8B87)
                              : const Color(0x668B6A3E)),
                    width: isCoptic ? 1.2 : 1.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 16,
                      offset: Offset(0, 4),
                      color: Color(0x2A000000),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // 1. Right: السابق (Previous)
                        _navChapterButton(
                          label: 'السابق',
                          enabled: hasPrevious,
                          onTap: _goToPreviousChapter,
                          dark: dark,
                        ),

                        // 2. Center: Checkbox with "تم القراءة" underneath
                        InkWell(
                          onTap: () => _markCompleted(!completed),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.scale(
                                  scale: 1.15,
                                  child: Checkbox(
                                    value: completed,
                                    activeColor: isCoptic
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF5D7C68),
                                    checkColor: isCoptic
                                        ? const Color(0xFF140E0A)
                                        : Colors.white,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    onChanged: (v) =>
                                        _markCompleted(v ?? false),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'تم القراءة',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: completed
                                        ? (isCoptic
                                              ? CopticColors.brightGold
                                              : const Color(0xFF5D7C68))
                                        : (isCoptic
                                              ? CopticColors.ivoryText
                                              : (dark
                                                    ? const Color(0xFFF1EDE5)
                                                    : const Color(0xFF764622))),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 3. Left: التالي (Next)
                        _navChapterButton(
                          label: 'التالي',
                          enabled: hasNext,
                          onTap: _goToNextChapter,
                          dark: dark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChapterCommentaryScreen(
                              bookName: widget.bookName,
                              chapterNumber: widget.chapterNumber,
                              showOpenBibleButton: false,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isCoptic
                              ? const Color(0x28E5B56A)
                              : (dark
                                    ? const Color(0x22FFFFFF)
                                    : const Color(0x1E764622)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCoptic
                                ? const Color(0x55E5B56A)
                                : (dark
                                      ? const Color(0x445D8B87)
                                      : const Color(0x448B6A3E)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 16,
                              color: isCoptic
                                  ? CopticColors.brightGold
                                  : (dark
                                        ? const Color(0xFFF1EDE5)
                                        : const Color(0xFF764622)),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'تفسير هذا الإصحاح (القمص أنطونيوس فكري • القمص تادرس يعقوب)',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isCoptic
                                        ? CopticColors.brightGold
                                        : (dark
                                              ? const Color(0xFFF1EDE5)
                                              : const Color(0xFF764622)),
                                  ),
                                ),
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
    );
  }

  Widget _navChapterButton({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    required bool dark,
  }) {
    final bg = dark ? const Color(0x33FFFFFF) : const Color(0x226D4C41);
    final textColor = dark ? const Color(0xFFF1EDE5) : const Color(0xFF764622);

    return Opacity(
      opacity: enabled ? 1.0 : 0.32,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dark ? const Color(0x445D8B87) : const Color(0x668B6A3E),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
