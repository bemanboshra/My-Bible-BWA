import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/commentary_models.dart';
import 'gzip_decoder.dart';

class VerseCommentaryMatch {
  final List<CommentaryBlock> blocks;
  final bool isExact;
  final bool isChapterIntroFallback;
  final List<int> matchedVerses;

  const VerseCommentaryMatch({
    required this.blocks,
    required this.isExact,
    this.isChapterIntroFallback = false,
    this.matchedVerses = const [],
  });
}

BookCommentary _decodeAndParseBookInIsolate(Uint8List gzBytes) {
  final jsonStr = decodeGzipUtf8Sync(gzBytes);
  final map = jsonDecode(jsonStr) as Map<String, dynamic>;
  return BookCommentary.fromJson(map);
}

class CommentaryService {
  static const Map<String, String> _bookFileIds = {
    // Old Testament (39)
    'التكوين': 'ot_01_genesis',
    'الخروج': 'ot_02_exodus',
    'اللاويين': 'ot_03_leviticus',
    'العدد': 'ot_04_numbers',
    'التثنية': 'ot_05_deuteronomy',
    'يشوع': 'ot_06_joshua',
    'القضاة': 'ot_07_judges',
    'راعوث': 'ot_08_ruth',
    'صموئيل الأول': 'ot_09_1samuel',
    'صموئيل الثاني': 'ot_10_2samuel',
    'الملوك الأول': 'ot_11_1kings',
    'الملوك الثاني': 'ot_12_2kings',
    'أخبار الأيام الأول': 'ot_13_1chronicles',
    'أخبار الأيام الثاني': 'ot_14_2chronicles',
    'عزرا': 'ot_15_ezra',
    'نحميا': 'ot_16_nehemiah',
    'أستير': 'ot_17_esther',
    'أيوب': 'ot_18_job',
    'المزامير': 'ot_19_psalms',
    'الأمثال': 'ot_20_proverbs',
    'الجامعة': 'ot_21_ecclesiastes',
    'نشيد الأنشاد': 'ot_22_songofsongs',
    'إشعياء': 'ot_23_isaiah',
    'إرميا': 'ot_24_jeremiah',
    'مراثي إرميا': 'ot_25_lamentations',
    'حزقيال': 'ot_26_ezekiel',
    'دانيال': 'ot_27_daniel',
    'هوشع': 'ot_28_hosea',
    'يوئيل': 'ot_29_joel',
    'عاموس': 'ot_30_amos',
    'عوبديا': 'ot_31_obadiah',
    'يونان': 'ot_32_jonah',
    'ميخا': 'ot_33_micah',
    'ناحوم': 'ot_34_nahum',
    'حبقوق': 'ot_35_habakkuk',
    'صفنيا': 'ot_36_zephaniah',
    'حجي': 'ot_37_haggai',
    'زكريا': 'ot_38_zechariah',
    'ملاخي': 'ot_39_malachi',

    // Canonical / Deuterocanonical (10)
    'طوبيا': 'cn_01_tobit',
    'يهوديت': 'cn_02_judith',
    'تتمة أستير': 'cn_03_esther_add',
    'الحكمة': 'cn_04_wisdom',
    'يشوع بن سيراخ': 'cn_05_sirach',
    'باروخ': 'cn_06_baruch',
    'تتمة دانيال': 'cn_07_daniel_add',
    'المكابيين الأول': 'cn_08_1maccabees',
    'المكابيين الثاني': 'cn_09_2maccabees',
    'المزمور 151': 'cn_10_psalm151',

    // New Testament (27)
    'متى': 'nt_01_matthew',
    'مرقس': 'nt_02_mark',
    'لوقا': 'nt_03_luke',
    'يوحنا': 'nt_04_john',
    'أعمال الرسل': 'nt_05_acts',
    'رومية': 'nt_06_romans',
    'كورنثوس الأولى': 'nt_07_1corinthians',
    'كورنثوس الثانية': 'nt_08_2corinthians',
    'غلاطية': 'nt_09_galatians',
    'أفسس': 'nt_10_ephesians',
    'فيلبي': 'nt_11_philippians',
    'كولوسي': 'nt_12_colossians',
    'تسالونيكي الأولى': 'nt_13_1thessalonians',
    'تسالونيكي الثانية': 'nt_14_2thessalonians',
    'تيموثاوس الأولى': 'nt_15_1timothy',
    'تيموثاوس الثانية': 'nt_16_2timothy',
    'تيطس': 'nt_17_titus',
    'فليمون': 'nt_18_philemon',
    'عبرانيين': 'nt_19_hebrews',
    'يعقوب': 'nt_20_james',
    'بطرس الأولى': 'nt_21_1peter',
    'بطرس الثانية': 'nt_22_2peter',
    'يوحنا الأولى': 'nt_23_1john',
    'يوحنا الثانية': 'nt_24_2john',
    'يوحنا الثالثة': 'nt_25_3john',
    'يهوذا': 'nt_26_jude',
    'رؤيا يوحنا اللاهوتي': 'nt_27_revelation',
    'آلام وقيامة المسيح': 'passion_resurrection',
  };

  static const Set<String> _tadrosUnavailableBooks = {
    'تتمة أستير',
    'باروخ',
    'تتمة دانيال',
    'المكابيين الأول',
    'المكابيين الثاني',
    'آلام وقيامة المسيح',
  };

  static const int _maxCachedBooks = 6;
  static final LinkedHashMap<String, BookCommentary> _bookCache =
      LinkedHashMap<String, BookCommentary>();
  static final Map<String, Future<BookCommentary?>> _inFlight = {};

  static Map<String, BookIntro>? _introsCache;
  static Future<Map<String, BookIntro>>? _introsFuture;

  static String commentatorName(String authorId) {
    return authorId == 'tadros'
        ? 'القمص تادرس يعقوب ملطي'
        : 'القمص أنطونيوس فكري';
  }

  static String commentatorShortName(String authorId) {
    return authorId == 'tadros' ? 'القمص تادرس يعقوب' : 'القمص أنطونيوس فكري';
  }

  static bool isAvailable(String authorId, String bookName) {
    if (!_bookFileIds.containsKey(bookName)) return false;
    if (authorId == 'tadros' && _tadrosUnavailableBooks.contains(bookName)) {
      return false;
    }
    return true;
  }

  static String fallbackAuthorFor(String authorId, String bookName) {
    if (isAvailable(authorId, bookName)) return authorId;
    return 'fikry';
  }

  static BookCommentary? getCachedBook(String authorId, String bookName) {
    final key = '$authorId|$bookName';
    final cached = _bookCache.remove(key);
    if (cached != null) {
      _bookCache[key] = cached; // refresh LRU position
    }
    return cached;
  }

  static Future<BookCommentary?> loadBook(
    String authorId,
    String bookName,
  ) async {
    final fileId = _bookFileIds[bookName];
    if (fileId == null) return null;
    if (authorId == 'tadros' && _tadrosUnavailableBooks.contains(bookName)) {
      return null;
    }

    final key = '$authorId|$bookName';
    final existing = getCachedBook(authorId, bookName);
    if (existing != null) return existing;

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final future = _loadBookInternal(authorId, bookName, fileId, key);
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  /// Asynchronously loads and caches a book in the background without blocking.
  static void preloadBook(String authorId, String bookName) {
    if (getCachedBook(authorId, bookName) != null) return;
    loadBook(authorId, bookName);
  }

  static Future<BookCommentary?> _loadBookInternal(
    String authorId,
    String bookName,
    String fileId,
    String cacheKey,
  ) async {
    try {
      final path = 'assets/data/commentary/$authorId/$fileId.json.gz';
      final data = await rootBundle.load(path);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final BookCommentary book;
      if (kIsWeb) {
        final jsonStr = await decodeGzipUtf8(bytes);
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        book = BookCommentary.fromJson(map);
      } else {
        book = await compute(_decodeAndParseBookInIsolate, bytes);
      }

      _bookCache.remove(cacheKey);
      _bookCache[cacheKey] = book;
      while (_bookCache.length > _maxCachedBooks) {
        _bookCache.remove(_bookCache.keys.first);
      }
      return book;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, BookIntro>> getAllBookIntros() async {
    if (_introsCache != null) return _introsCache!;
    if (_introsFuture != null) return _introsFuture!;

    _introsFuture = _loadIntrosInternal();
    try {
      _introsCache = await _introsFuture!;
      return _introsCache!;
    } finally {
      _introsFuture = null;
    }
  }

  static BookIntro? getCachedBookIntro(String bookName) {
    return _introsCache?[bookName];
  }

  static Future<BookIntro?> getBookIntro(String bookName) async {
    final map = await getAllBookIntros();
    return map[bookName];
  }

  static Future<Map<String, BookIntro>> _loadIntrosInternal() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/commentary/book_intros.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final map = <String, BookIntro>{};
      decoded.forEach((bookName, value) {
        if (value is Map) {
          map[bookName] = BookIntro.fromJson(
            bookName,
            Map<String, dynamic>.from(value),
          );
        }
      });
      return map;
    } catch (_) {
      return {};
    }
  }

  static CommentarySection? getChapterSection(
    BookCommentary book,
    String bookName,
    int chapterNumber,
  ) {
    if (book.chapters.containsKey(chapterNumber)) {
      return book.chapters[chapterNumber];
    }
    if (bookName == 'المزمور 151') {
      return book.chapters[1] ?? book.chapters[151];
    }
    return null;
  }

  /// Extracts the commentary blocks matching [targetVerses], with a smart fallback
  /// to the enclosing verse-range section or chapter intro when an author groups verses.
  static VerseCommentaryMatch extractVerseBlocks(
    CommentarySection chapter,
    List<int> targetVerses,
  ) {
    final blocks = chapter.blocks;
    if (blocks.isEmpty || targetVerses.isEmpty) {
      return VerseCommentaryMatch(
        blocks: blocks.take(6).toList(),
        isExact: false,
        isChapterIntroFallback: true,
      );
    }

    final sortedTargets = targetVerses.toSet().toList()..sort();
    final minTarget = sortedTargets.first;
    final maxTarget = sortedTargets.last;

    // 1. Direct verse tag match (or explicit verse range mentioned inside heading/verse block)
    final matchedIndices = <int>[];
    for (int i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (b.verses.any((v) => v >= minTarget && v <= maxTarget)) {
        matchedIndices.add(i);
      }
    }

    if (matchedIndices.isNotEmpty) {
      final result = <CommentaryBlock>[];
      final seenIndices = <int>{};

      // Include immediately preceding heading if it introduces the first matched verse block
      final firstIdx = matchedIndices.first;
      if (firstIdx > 0 &&
          blocks[firstIdx - 1].type == CommentaryBlockType.heading) {
        seenIndices.add(firstIdx - 1);
        result.add(blocks[firstIdx - 1]);
      }

      for (final idx in matchedIndices) {
        if (seenIndices.add(idx)) {
          result.add(blocks[idx]);
        }
      }

      final collectedVerses = <int>{
        for (final b in result) ...b.verses,
      }.toList()..sort();

      return VerseCommentaryMatch(
        blocks: result,
        isExact: true,
        matchedVerses: collectedVerses,
      );
    }

    // 2. Fallback: find the enclosing verse anchor group (largest anchor <= minTarget)
    List<int> bestAnchorVerses = [];
    int bestAnchorAnchorVal = -1;

    for (final b in blocks) {
      if (b.verses.isEmpty) continue;
      final anchorMin = b.verses.first;
      if (anchorMin <= minTarget && anchorMin > bestAnchorAnchorVal) {
        bestAnchorAnchorVal = anchorMin;
        bestAnchorVerses = b.verses;
      }
    }

    if (bestAnchorAnchorVal != -1) {
      final fallbackBlocks = <CommentaryBlock>[];
      for (int i = 0; i < blocks.length; i++) {
        final b = blocks[i];
        if (b.verses.isNotEmpty && b.verses.first == bestAnchorAnchorVal) {
          if (fallbackBlocks.isEmpty &&
              i > 0 &&
              blocks[i - 1].type == CommentaryBlockType.heading) {
            fallbackBlocks.add(blocks[i - 1]);
          }
          fallbackBlocks.add(b);
        }
      }
      if (fallbackBlocks.isNotEmpty) {
        return VerseCommentaryMatch(
          blocks: fallbackBlocks,
          isExact: false,
          matchedVerses: bestAnchorVerses,
        );
      }
    }

    // 3. Fallback to chapter introduction blocks before first verse anchor
    final introBlocks = <CommentaryBlock>[];
    for (final b in blocks) {
      if (b.verses.isEmpty) {
        introBlocks.add(b);
      } else {
        break;
      }
    }

    return VerseCommentaryMatch(
      blocks: introBlocks.isNotEmpty ? introBlocks : blocks.take(8).toList(),
      isExact: false,
      isChapterIntroFallback: true,
    );
  }

  static bool isPassionWeekBook(String bookName) =>
      bookName == 'آلام وقيامة المسيح';

  /// Locates the block index that defines or contains the given [anchor].
  static int findAnchorBlockIndex(CommentarySection section, String anchor) {
    final clean = anchor.trim().replaceAll('#', '');
    if (clean.isEmpty) return -1;
    for (int i = 0; i < section.blocks.length; i++) {
      if (section.blocks[i].anchors.contains(clean)) {
        return i;
      }
    }
    final unparen = clean.replaceAll('(', '').replaceAll(')', '').trim();
    for (int i = 0; i < section.blocks.length; i++) {
      for (final a in section.blocks[i].anchors) {
        if (a.replaceAll('(', '').replaceAll(')', '').trim() == unparen) {
          return i;
        }
      }
    }
    return -1;
  }

  /// Extracts the contiguous sequence of blocks belonging to a specific [anchor].
  static List<CommentaryBlock> extractAnchorBlocks(
    CommentarySection section,
    String anchor,
  ) {
    final startIdx = findAnchorBlockIndex(section, anchor);
    if (startIdx == -1) return const [];
    final result = <CommentaryBlock>[section.blocks[startIdx]];
    for (int i = startIdx + 1; i < section.blocks.length; i++) {
      final b = section.blocks[i];
      if (b.anchors.any((a) =>
          a.contains('مت') ||
          a.contains('مر') ||
          a.contains('لو') ||
          a.contains('يو') ||
          a.contains('تطهير'))) {
        if (!b.anchors.any((a) => a.startsWith('end-'))) {
          break;
        }
      }
      result.add(b);
      if (b.anchors.any((a) => a.startsWith('end-'))) {
        break;
      }
    }
    return result;
  }
}
