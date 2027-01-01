import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/bible_search_result.dart';

class BibleTextService {
  static Map<String, dynamic>? _bibleData;
  static Map<String, Map<String, String>>? _chapterTitles;

  static const Map<String, String> _canonicalFiles = {
    'طوبيا': 'assets/data/canonical_books/tobias.json',
    'يهوديت': 'assets/data/canonical_books/judith.json',
    'تتمة أستير': 'assets/data/canonical_books/esther_additions.json',
    'الحكمة': 'assets/data/canonical_books/wisdom.json',
    'يشوع بن سيراخ': 'assets/data/canonical_books/sirach.json',
    'باروخ': 'assets/data/canonical_books/baruch.json',
    'تتمة دانيال': 'assets/data/canonical_books/daniel_additions.json',
    'المكابيين الأول': 'assets/data/canonical_books/1_maccabees.json',
    'المكابيين الثاني': 'assets/data/canonical_books/2_maccabees.json',
    'المزمور 151': 'assets/data/canonical_books/psalm_151.json',
  };

  static Future<void> loadBibleData() async {
    if (_bibleData == null) {
      final data = <String, dynamic>{};

      try {
        final response =
            await rootBundle.loadString('assets/data/bible_text.json');

        data.addAll(
          Map<String, dynamic>.from(
            jsonDecode(response),
          ),
        );
      } catch (e) {
        debugPrint('Error loading main Bible text: $e');
      }

      for (final entry in _canonicalFiles.entries) {
        try {
          final response = await rootBundle.loadString(entry.value);

          data.addAll(
            Map<String, dynamic>.from(
              jsonDecode(response),
            ),
          );
        } catch (e) {
          debugPrint(
            'Error loading canonical book ${entry.key}: $e',
          );
        }
      }

      _bibleData = data;
    }

    if (_chapterTitles == null) {
      final titles = <String, Map<String, String>>{};
      try {
        final response =
            await rootBundle.loadString('assets/data/psalm_titles.json');
        final decoded = Map<String, dynamic>.from(jsonDecode(response));
        for (final entry in decoded.entries) {
          if (entry.value is Map) {
            titles[entry.key] = (entry.value as Map).map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            );
          }
        }
      } catch (e) {
        debugPrint('Error loading psalm titles: $e');
      }
      _chapterTitles = titles;
    }
  }

  static String? getChapterTitle(
    String bookName,
    int chapterNumber,
  ) {
    final title = _chapterTitles?[bookName]?[chapterNumber.toString()];
    if (title == null || title.trim().isEmpty) return null;
    return title;
  }

  static List<String> getChapterVerses(
    String bookName,
    int chapterNumber,
  ) {
    if (_bibleData == null) return [];

    try {
      final bookData = _bibleData![bookName];

      var chapterData = bookData?[chapterNumber.toString()];

      // Psalm 151 may be stored in the JSON under key "151"
      // while the app displays it as chapter 1.
      if (chapterData == null &&
          bookName == 'المزمور 151' &&
          chapterNumber == 1) {
        chapterData = bookData?['151'];
      }

      if (chapterData != null) {
        return List<String>.from(chapterData);
      }
    } catch (e) {
      debugPrint('Error parsing verses: $e');
    }

    return [];
  }

  static String _normalizeArabic(String text) {
    var value = text.toLowerCase().trim();

    // Remove Arabic diacritics and Quranic marks.
    value = value.replaceAll(
      RegExp(
        r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]',
      ),
      '',
    );

    // Unify common Arabic letter variations.
    value = value
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه');

    // Remove tatweel and punctuation while keeping Arabic/Latin/digits.
    value = value.replaceAll('ـ', '');

    value = value.replaceAll(
      RegExp(
        r'[^\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFFa-z0-9\s]',
      ),
      ' ',
    );

    value = value.replaceAll(
      RegExp(r'\s+'),
      ' ',
    ).trim();

    return value;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;

    if (a.isEmpty) return b.length;

    if (b.isEmpty) return a.length;

    var previous = List<int>.generate(
      b.length + 1,
      (i) => i,
    );

    for (var i = 0; i < a.length; i++) {
      final current = List<int>.filled(
        b.length + 1,
        0,
      );

      current[0] = i + 1;

      for (var j = 0; j < b.length; j++) {
        final cost =
            a.codeUnitAt(i) == b.codeUnitAt(j) ? 0 : 1;

        current[j + 1] = [
          current[j] + 1,
          previous[j + 1] + 1,
          previous[j] + cost,
        ].reduce(
          (x, y) => x < y ? x : y,
        );
      }

      previous = current;
    }

    return previous[b.length];
  }

  static double _searchScore(
    String query,
    String text,
  ) {
    final q = _normalizeArabic(query);
    final t = _normalizeArabic(text);

    if (q.isEmpty || t.isEmpty) return 0;

    // 1. Exact phrase match: highest score
    if (t.contains(q)) return 1000;

    final queryWords = q
        .split(' ')
        .where((e) => e.isNotEmpty)
        .toList();

    if (queryWords.isEmpty) return 0;

    // 2. Direct word matches (fast substring check without heavy matrix loops)
    int directMatches = 0;
    for (final qw in queryWords) {
      if (t.contains(qw)) {
        directMatches++;
      }
    }

    // If all words matched directly, give high score
    if (directMatches == queryWords.length) {
      return 500;
    }

    // If multiple words and some matched directly
    if (queryWords.length > 1 && directMatches > 0) {
      return (directMatches / queryWords.length) * 100;
    }

    // 3. Fallback fuzzy check: only for words with length >= 4 and similar length
    if (queryWords.length == 1 && q.length >= 4) {
      final textWords = t
          .split(' ')
          .where((e) => e.isNotEmpty)
          .toList();

      for (final tw in textWords) {
        if (tw.length >= 3 && (tw.length - q.length).abs() <= 2) {
          final distance = _levenshtein(q, tw);
          final maxLength = q.length > tw.length ? q.length : tw.length;
          final similarity = 1 - (distance / maxLength);
          if (similarity >= 0.72) {
            return similarity * 50;
          }
        }
      }
    }

    return 0;
  }

  static Future<List<BibleSearchResult>> searchAll(
    String query,
  ) async {
    await loadBibleData();

    final normalizedQuery = _normalizeArabic(query);

    if (normalizedQuery.isEmpty || _bibleData == null) {
      return [];
    }

    final scoredResults =
        <MapEntry<double, BibleSearchResult>>[];

    for (final bookEntry in _bibleData!.entries) {
      // Ignore malformed/non-book entries instead of stopping the entire search.
      if (bookEntry.value is! Map) continue;

      final chapters =
          Map<String, dynamic>.from(bookEntry.value as Map);

      for (final chapterEntry in chapters.entries) {
        final chapter =
            int.tryParse(chapterEntry.key);

        if (chapter == null ||
            chapterEntry.value is! List) {
          continue;
        }

        final verseList =
            List<String>.from(chapterEntry.value as List);

        for (int i = 0; i < verseList.length; i++) {
          final verseText = verseList[i];

          final score =
              _searchScore(normalizedQuery, verseText);

          if (score > 0) {
            scoredResults.add(
              MapEntry(
                score,
                BibleSearchResult(
                  bookName: bookEntry.key,
                  chapter: chapter,
                  verse: i + 1,
                  text: verseText,
                ),
              ),
            );
          }
        }
      }
    }

    if (_chapterTitles != null) {
      for (final bookEntry in _chapterTitles!.entries) {
        for (final chapterEntry in bookEntry.value.entries) {
          final chapter = int.tryParse(chapterEntry.key);
          if (chapter == null) continue;
          final titleText = chapterEntry.value;
          final score = _searchScore(normalizedQuery, titleText);
          if (score > 0) {
            scoredResults.add(
              MapEntry(
                score,
                BibleSearchResult(
                  bookName: bookEntry.key,
                  chapter: chapter,
                  verse: 0,
                  text: titleText,
                  isTitle: true,
                ),
              ),
            );
          }
        }
      }
    }

    // Exact/closest matches first, then keep the result list manageable.
    scoredResults.sort(
      (a, b) => b.key.compareTo(a.key),
    );

    return scoredResults
        .take(150)
        .map((e) => e.value)
        .toList();
  }
}