import '../data/bible_books.dart';
import '../data/canonical_books.dart';

/// Represents a parsed biblical citation linking to a book, chapter, and verse range.
class BiblicalCitation {
  final String rawText;
  final String bookName;
  final int chapter;
  final int startVerse;
  final int? endVerse;

  const BiblicalCitation({
    required this.rawText,
    required this.bookName,
    required this.chapter,
    required this.startVerse,
    this.endVerse,
  });

  String get targetVerseRangeLabel {
    if (endVerse != null && endVerse != startVerse) {
      return '$startVerse - $endVerse';
    }
    return '$startVerse';
  }

  String get displayLabel {
    return '$bookName $chapter : $targetVerseRangeLabel';
  }

  String get actionButtonLabel {
    if (endVerse != null && endVerse != startVerse) {
      return 'تفسير $bookName $chapter (آيات $startVerse - $endVerse)';
    }
    return 'تفسير $bookName $chapter (آية $startVerse)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiblicalCitation &&
          runtimeType == other.runtimeType &&
          bookName == other.bookName &&
          chapter == other.chapter &&
          startVerse == other.startVerse &&
          endVerse == other.endVerse;

  @override
  int get hashCode => Object.hash(bookName, chapter, startVerse, endVerse);

  @override
  String toString() =>
      'BiblicalCitation($bookName $chapter:$startVerse${endVerse != null ? '-$endVerse' : ''})';
}

/// Utility for extracting clickable biblical citations from commentary text.
class BibleCitationParser {
  static final Map<String, String> _abbreviations = {
    // New Testament
    'مت': 'متى',
    'متى': 'متى',
    'إنجيل متى': 'متى',
    'مر': 'مرقس',
    'مرقس': 'مرقس',
    'إنجيل مرقس': 'مرقس',
    'لو': 'لوقا',
    'لوقا': 'لوقا',
    'إنجيل لوقا': 'لوقا',
    'يو': 'يوحنا',
    'يوحنا': 'يوحنا',
    'إنجيل يوحنا': 'يوحنا',
    'اع': 'أعمال الرسل',
    'أع': 'أعمال الرسل',
    'أعمال': 'أعمال الرسل',
    'أعمال الرسل': 'أعمال الرسل',
    'رو': 'رومية',
    'رومية': 'رومية',
    '1كو': 'كورنثوس الأولى',
    '١كو': 'كورنثوس الأولى',
    '2كو': 'كورنثوس الثانية',
    '٢كو': 'كورنثوس الثانية',
    'غل': 'غلاطية',
    'غلاطية': 'غلاطية',
    'أف': 'أفسس',
    'اف': 'أفسس',
    'أفسس': 'أفسس',
    'في': 'فيلبي',
    'فيلبي': 'فيلبي',
    'كو': 'كولوسي',
    'كولوسي': 'كولوسي',
    '1تس': 'تسالونيكي الأولى',
    '2تس': 'تسالونيكي الثانية',
    '1تي': 'تيموثاوس الأولى',
    '2تي': 'تيموثاوس الثانية',
    'تي': 'تيطس',
    'تيطس': 'تيطس',
    'فل': 'فليمون',
    'فليمون': 'فليمون',
    'عب': 'عبرانيين',
    'عبرانيين': 'عبرانيين',
    'يع': 'يعقوب',
    'يعقوب': 'يعقوب',
    '1بط': 'بطرس الأولى',
    '2بط': 'بطرس الثانية',
    '1يو': 'يوحنا الأولى',
    '2يو': 'يوحنا الثانية',
    '3يو': 'يوحنا الثالثة',
    'يه': 'يهوذا',
    'يهوذا': 'يهوذا',
    'رؤ': 'رؤيا يوحنا اللاهوتي',
    'رؤيا': 'رؤيا يوحنا اللاهوتي',

    // Old Testament
    'تك': 'التكوين',
    'تكوين': 'التكوين',
    'الخروج': 'الخروج',
    'خر': 'الخروج',
    'لا': 'اللاويين',
    'لاويين': 'اللاويين',
    'عد': 'العدد',
    'تث': 'التثنية',
    'يش': 'يشوع',
    'قض': 'القضاة',
    'را': 'راعوث',
    '1صم': 'صموئيل الأول',
    '2صم': 'صموئيل الثاني',
    '1مل': 'الملوك الأول',
    '2مل': 'الملوك الثاني',
    'مز': 'المزامير',
    'أم': 'الأمثال',
    'ام': 'الأمثال',
    'جا': 'الجامعة',
    'نش': 'نشيد الأنشاد',
    'إش': 'إشعياء',
    'اش': 'إشعياء',
    'إر': 'إرميا',
    'ار': 'إرميا',
    'مرا': 'مراثي إرميا',
    'حز': 'حزقيال',
    'دا': 'دانيال',
    'هو': 'هوشع',
    'يوئيل': 'يوئيل',
    'عا': 'عاموس',
    'عوبديا': 'عوبديا',
    'يون': 'يونان',
    'مي': 'ميخا',
    'نا': 'ناحوم',
    'حب': 'حبقوق',
    'صف': 'صفنيا',
    'حج': 'حجي',
    'زك': 'زكريا',
    'مل': 'ملاخي',
  };

  static final Map<String, int> _bookMaxChapters = _initMaxChapters();

  static final RegExp _pattern = RegExp(
    r'(?:[\(\[]\s*)?'
    r'(متى|مرقس|لوقا|يوحنا|مت|مر|لو|يو|إنجيل متى|إنجيل مرقس|إنجيل لوقا|إنجيل يوحنا|'
    r'أعمال الرسل|أعمال|اع|أع|رومية|رو|غلاطية|غل|أفسس|أف|اف|فيلبي|في|كولوسي|كو|'
    r'عبرانيين|عب|يعقوب|يع|بطرس الأولى|1بط|بطرس الثانية|2بط|يوحنا الأولى|1يو|'
    r'يهوذا|يه|رؤيا|رؤ|التكوين|تك|الخروج|خر|اللاويين|لا|المزامير|مز|إشعياء|إش|اش|إرميا|إر|ار)'
    r'\s*(\d+)'
    r'(?:\s*:\s*(\d+)(?:\s*[-،]\s*(\d+))?)?'
    r'(?:\s*[\)\]])?',
  );

  static final Map<String, List<BiblicalCitation>> _citationCache = {};

  static Map<String, int> _initMaxChapters() {
    final map = <String, int>{};
    for (final b in oldTestamentBooks) {
      map[b.name] = b.chapters;
    }
    for (final b in newTestamentBooks) {
      map[b.name] = b.chapters;
    }
    for (final b in canonicalBooks) {
      map[b.name] = b.chapters;
    }
    return map;
  }

  static int getMaxChapters(String bookName) {
    return _bookMaxChapters[bookName] ?? 50;
  }

  /// Extracts all valid biblical citations found in [text].
  /// If [excludeCurrent] is true and [currentBook] & [currentChapter] are provided,
  /// citations that refer back to the exact current chapter are filtered out so that
  /// only parallel cross-reference citations (e.g. to Matthew from Mark) are surfaced.
  static List<BiblicalCitation> extractCitations(
    String text, {
    String? currentBook,
    int? currentChapter,
    bool excludeCurrent = false,
  }) {
    if (text.isEmpty) return const [];

    // Fast check: if string doesn't even contain common book abbreviations, exit immediately
    if (!text.contains('مت') &&
        !text.contains('مر') &&
        !text.contains('لو') &&
        !text.contains('يو') &&
        !text.contains('اع') &&
        !text.contains('أع') &&
        !text.contains('رو') &&
        !text.contains('غل') &&
        !text.contains('أف') &&
        !text.contains('اف') &&
        !text.contains('في') &&
        !text.contains('كو') &&
        !text.contains('عب') &&
        !text.contains('يع') &&
        !text.contains('بط') &&
        !text.contains('يه') &&
        !text.contains('رؤ')) {
      return const [];
    }

    final cacheKey = '$currentBook|$currentChapter|$excludeCurrent|$text';
    final cached = _citationCache[cacheKey];
    if (cached != null) return cached;

    // Remove zero-width spaces, joiners, BOM
    final cleaned = text
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), ' ')
        .replaceAll('&zwnj;', ' ');

    final results = <BiblicalCitation>[];
    final seen = <String>{};

    for (final match in _pattern.allMatches(cleaned)) {
      final raw = match.group(0)?.trim() ?? '';
      final bookKey = match.group(1)?.trim() ?? '';
      final n1Str = match.group(2);
      final n2Str = match.group(3);
      final n3Str = match.group(4);

      if (n1Str == null) continue;
      final canonicalBook = _abbreviations[bookKey];
      if (canonicalBook == null) continue;

      final n1 = int.tryParse(n1Str);
      if (n1 == null) continue;

      final n2 = n2Str != null ? int.tryParse(n2Str) : null;
      final n3 = n3Str != null ? int.tryParse(n3Str) : null;

      final maxCh = getMaxChapters(canonicalBook);

      int chapter;
      int startVerse;
      int? endVerse;

      if (n2 == null) {
        // e.g. مت 18 (whole chapter reference)
        chapter = n1.clamp(1, maxCh);
        startVerse = 1;
        endVerse = null;
      } else if (n3 != null) {
        // 3 numbers: e.g. 1:17-8 or 11:1-11 or 29:20-34
        if (n1 > maxCh) {
          // n1 cannot be chapter (e.g. 29:20-34 in Matthew where max=28)
          chapter = n2.clamp(1, maxCh);
          startVerse = n1;
          endVerse = n3;
        } else if (n2 > maxCh) {
          // n2 cannot be chapter
          chapter = n1.clamp(1, maxCh);
          startVerse = n2;
          endVerse = n3;
        } else if (n1 < n3 && n3 < n2) {
          // e.g. 1:17-8 (verse 1 to 8 in chapter 17)
          chapter = n2.clamp(1, maxCh);
          startVerse = n1;
          endVerse = n3;
        } else if (n2 < n3) {
          // e.g. 11:1-11 (verses 1 to 11 in chapter 11)
          chapter = n1.clamp(1, maxCh);
          startVerse = n2;
          endVerse = n3;
        } else {
          chapter = n2.clamp(1, maxCh);
          startVerse = n1;
          endVerse = n3;
        }
      } else {
        // 2 numbers: e.g. 28:16
        if (n1 > maxCh) {
          chapter = n2.clamp(1, maxCh);
          startVerse = n1;
        } else if (n2 > maxCh) {
          chapter = n1.clamp(1, maxCh);
          startVerse = n2;
        } else {
          // Arabic citation standard: (مت28:16) -> verse 28 in chapter 16
          chapter = n2.clamp(1, maxCh);
          startVerse = n1;
        }
      }

      if (excludeCurrent &&
          currentBook != null &&
          currentChapter != null &&
          canonicalBook == currentBook &&
          chapter == currentChapter) {
        continue;
      }

      final key = '$canonicalBook:$chapter:$startVerse:$endVerse';
      if (seen.add(key)) {
        results.add(
          BiblicalCitation(
            rawText: raw,
            bookName: canonicalBook,
            chapter: chapter,
            startVerse: startVerse,
            endVerse: endVerse,
          ),
        );
      }
    }

    _citationCache[cacheKey] = results;
    return results;
  }
}
