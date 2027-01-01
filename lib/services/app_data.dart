import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/bible_books.dart';
import '../data/bible_pharmacy_data.dart';
import '../models/bible_book.dart';
import '../models/meditation.dart';
import '../models/pharmacy_category.dart';
import 'bible_text_service.dart';

class AppData {
  static const String _completionKey = 'completion_times';
  static const String _lastBookKey = 'last_reading_book';
  static const String _lastChapterKey = 'last_reading_chapter';
  static const String _lastVerseKey = 'last_reading_verse';
  static const String _favoritesKey = 'favorite_verses';
  static const String _highlightsKey = 'verse_highlights';
  static const String _highlightedVersesKey = 'highlighted_verses_data';
  static const String _userMeditationsKey = 'user_meditations';
  static const String _userPharmacyVersesKey = 'user_pharmacy_verses';
  static const String _customCategoriesKey = 'custom_pharmacy_categories';
  static const String _pharmacyNotesKey = 'pharmacy_notes_overrides';
  static const String _fontSizeKey = 'reading_font_size';
  static const String _wordSpacingKey = 'reading_word_spacing';
  static const String _lineHeightKey = 'reading_line_height';
  static const String _readingThemeKey = 'reading_theme_mode';
  static const String _displayModeKey = 'reading_display_mode';
  static const String _darkModeKey = 'dark_mode';
  static const String _copticThemeKey = 'coptic_theme';
  static const String _appFontSizeKey = 'app_font_size_scale';
  static const String _bibleFontKey = 'bible_font_family';
  static const String _preferredCommentatorKey = 'preferred_commentator';
  static const String _lastUsedCommentatorKey = 'last_used_commentator';
  static const String _dailyVerseNotifEnabledKey = 'daily_verse_notif_enabled';
  static const String _dailyVerseNotifHourKey = 'daily_verse_notif_hour';
  static const String _dailyVerseNotifMinuteKey = 'daily_verse_notif_minute';

  static Map<String, DateTime> completionTimes = {};
  static String? lastReadingBook;
  static int? lastReadingChapter;
  static int? lastReadingVerse;
  static List<Map<String, dynamic>> favoriteVerses = [];
  static Map<String, int> verseHighlights = {};
  static List<Map<String, dynamic>> highlightedVerses = [];
  static List<Meditation> userMeditations = [];
  static List<PharmacyVerse> userPharmacyVerses = [];
  static List<PharmacyCategory> customPharmacyCategories = [];
  static Map<String, String> pharmacyNotesOverrides = {};

  static double readingFontSize = 21;
  static double readingWordSpacing = 5.5;
  static double readingLineHeight = 2.25;
  static String readingTheme = 'app_dark';
  static bool connectedTextMode = false;
  static bool darkMode = false;
  static final ValueNotifier<bool> darkModeNotifier = ValueNotifier(false);
  static bool copticTheme = false;
  static final ValueNotifier<bool> copticThemeNotifier = ValueNotifier(false);

  static double appFontSizeScale = 1.0;
  static final ValueNotifier<double> appFontSizeNotifier = ValueNotifier(1.0);

  static bool dailyVerseNotificationEnabled = true;
  static int dailyVerseNotificationHour = 8;
  static int dailyVerseNotificationMinute = 0;

  static String bibleFontFamily = 'amiri';
  static final ValueNotifier<String> bibleFontNotifier = ValueNotifier('amiri');

  /// 'fikry', 'tadros', or 'last' (remembers last used commentator)
  static String preferredCommentator = 'fikry';
  static String lastUsedCommentator = 'fikry';
  static final ValueNotifier<String> commentatorNotifier =
      ValueNotifier('fikry');

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final savedData = prefs.getString(_completionKey);
      if (savedData != null) {
        final Map<String, dynamic> decoded = jsonDecode(savedData);
        completionTimes = {};
        decoded.forEach((key, value) {
          completionTimes[key] = DateTime.parse(value);
        });
      }
    } catch (_) {
      completionTimes = {};
    }

    lastReadingBook = prefs.getString(_lastBookKey);
    lastReadingChapter = prefs.getInt(_lastChapterKey);
    lastReadingVerse = prefs.getInt(_lastVerseKey);

    try {
      final savedFavorites = prefs.getString(_favoritesKey);
      if (savedFavorites != null) {
        favoriteVerses = List<Map<String, dynamic>>.from(
          (jsonDecode(savedFavorites) as List)
              .map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (_) {
      favoriteVerses = [];
    }

    try {
      final savedHighlights = prefs.getString(_highlightsKey);
      if (savedHighlights != null) {
        final Map<String, dynamic> decoded = jsonDecode(savedHighlights);
        verseHighlights = decoded.map((key, value) => MapEntry(key, value as int));
      }
    } catch (_) {
      verseHighlights = {};
    }

    try {
      final savedHighlightedVerses = prefs.getString(_highlightedVersesKey);
      if (savedHighlightedVerses != null) {
        highlightedVerses = List<Map<String, dynamic>>.from(
          (jsonDecode(savedHighlightedVerses) as List)
              .map((e) => Map<String, dynamic>.from(e)),
        );
      } else {
        highlightedVerses = [];
      }
    } catch (_) {
      highlightedVerses = [];
    }

    // If verseHighlights has entries not in highlightedVerses, sync them
    if (verseHighlights.isNotEmpty) {
      for (final entry in verseHighlights.entries) {
        final key = entry.key;
        final color = entry.value;
        if (!highlightedVerses.any((item) => item['key'] == key)) {
          final parts = key.split('|');
          if (parts.length >= 3) {
            final b = parts[0];
            final c = int.tryParse(parts[1]) ?? 1;
            final v = int.tryParse(parts[2]) ?? 1;
            final chapterVerses = BibleTextService.getChapterVerses(b, c);
            final text = (v - 1 >= 0 && v - 1 < chapterVerses.length)
                ? chapterVerses[v - 1]
                : '';
            highlightedVerses.add({
              'key': key,
              'book': b,
              'chapter': c,
              'verse': v,
              'text': text,
              'color': color,
              'date': DateTime.now().toIso8601String(),
            });
          }
        }
      }
    }

    try {
      final savedMeditations = prefs.getString(_userMeditationsKey);
      if (savedMeditations != null) {
        final List decoded = jsonDecode(savedMeditations);
        userMeditations = decoded
            .map((e) => Meditation.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        userMeditations = [];
      }
    } catch (_) {
      userMeditations = [];
    }

    try {
      final savedPharmacy = prefs.getString(_userPharmacyVersesKey);
      if (savedPharmacy != null) {
        final List decoded = jsonDecode(savedPharmacy);
        userPharmacyVerses = decoded
            .map((e) => PharmacyVerse.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        userPharmacyVerses = [];
      }
    } catch (_) {
      userPharmacyVerses = [];
    }

    try {
      final savedCustomCats = prefs.getString(_customCategoriesKey);
      if (savedCustomCats != null) {
        final List decoded = jsonDecode(savedCustomCats);
        customPharmacyCategories = decoded
            .map((e) => PharmacyCategory.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        customPharmacyCategories = [];
      }
    } catch (_) {
      customPharmacyCategories = [];
    }

    try {
      final savedNotes = prefs.getString(_pharmacyNotesKey);
      if (savedNotes != null) {
        final Map<String, dynamic> decoded = jsonDecode(savedNotes);
        pharmacyNotesOverrides = decoded.map((k, v) => MapEntry(k, v.toString()));
      } else {
        pharmacyNotesOverrides = {};
      }
    } catch (_) {
      pharmacyNotesOverrides = {};
    }

    readingFontSize = prefs.getDouble(_fontSizeKey) ?? 21;
    readingWordSpacing = prefs.getDouble(_wordSpacingKey) ?? 5.5;
    readingLineHeight = prefs.getDouble(_lineHeightKey) ?? 2.25;
    connectedTextMode = prefs.getBool(_displayModeKey) ?? false;
    darkMode = prefs.getBool(_darkModeKey) ?? false;
    darkModeNotifier.value = darkMode;
    copticTheme = prefs.getBool(_copticThemeKey) ?? false;
    copticThemeNotifier.value = copticTheme;

    appFontSizeScale = prefs.getDouble(_appFontSizeKey) ?? 1.0;
    appFontSizeNotifier.value = appFontSizeScale;

    dailyVerseNotificationEnabled =
        prefs.getBool(_dailyVerseNotifEnabledKey) ?? true;
    dailyVerseNotificationHour = prefs.getInt(_dailyVerseNotifHourKey) ?? 8;
    dailyVerseNotificationMinute = prefs.getInt(_dailyVerseNotifMinuteKey) ?? 0;

    bibleFontFamily = prefs.getString(_bibleFontKey) ?? 'amiri';
    bibleFontNotifier.value = bibleFontFamily;

    preferredCommentator = prefs.getString(_preferredCommentatorKey) ?? 'fikry';
    lastUsedCommentator = prefs.getString(_lastUsedCommentatorKey) ?? 'fikry';
    commentatorNotifier.value = activeCommentator;

    final savedTheme = prefs.getString(_readingThemeKey);
    if (savedTheme != null) {
      readingTheme = savedTheme;
    } else {
      readingTheme = darkMode ? 'app_dark' : 'warm_beige';
    }
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, String>{};

    completionTimes.forEach((key, value) {
      data[key] = value.toIso8601String();
    });

    await prefs.setString(_completionKey, jsonEncode(data));
  }

  static String makeKey(String book, int chapter) => '$book|$chapter';

  static bool isCompleted(String book, int chapter) =>
      completionTimes.containsKey(makeKey(book, chapter));

  static DateTime? getChapterDate(String book, int chapter) =>
      completionTimes[makeKey(book, chapter)];

  static Future<void> setCompleted(
    String book,
    int chapter,
    bool completed,
  ) async {
    final key = makeKey(book, chapter);

    if (completed) {
      completionTimes[key] = DateTime.now();
    } else {
      completionTimes.remove(key);
    }

    await save();
  }

  static Future<void> saveLastReading(
    String book,
    int chapter, {
    int? verse,
  }) async {
    lastReadingBook = book;
    lastReadingChapter = chapter;
    lastReadingVerse = verse;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_lastBookKey, book);
    await prefs.setInt(_lastChapterKey, chapter);

    if (verse != null) {
      await prefs.setInt(_lastVerseKey, verse);
    } else {
      await prefs.remove(_lastVerseKey);
    }
  }

  static String? getCurrentBook() => lastReadingBook;

  static int? getCurrentChapter() => lastReadingChapter;

  static int? getCurrentVerse() => lastReadingVerse;

  static int getBookCompletedCount(String book) {
    int count = 0;

    completionTimes.forEach((key, value) {
      if (key.startsWith('$book|')) count++;
    });

    return count;
  }

  static int getTestamentCompletedCount(List<BibleBook> books) {
    int count = 0;

    for (final book in books) {
      count += getBookCompletedCount(book.name);
    }

    return count;
  }

  static int getTestamentTotalChapters(List<BibleBook> books) {
    int total = 0;

    for (final book in books) {
      total += book.availableChapters.length;
    }

    return total;
  }

  static int getTotalCompletedChapters() => completionTimes.length;

  static int getTotalBibleChapters() =>
      getTestamentTotalChapters(oldTestamentBooks) +
      getTestamentTotalChapters(newTestamentBooks);

  static String favoriteKey(String book, int chapter, int verse) =>
      '$book|$chapter|$verse';

  static bool isFavorite(String book, int chapter, int verse) {
    final key = favoriteKey(book, chapter, verse);

    return favoriteVerses.any(
      (item) => item['key'] == key,
    );
  }

  static Future<void> toggleFavorite({
    required String book,
    required int chapter,
    required int verse,
    required String text,
  }) async {
    final key = favoriteKey(book, chapter, verse);

    final index = favoriteVerses.indexWhere(
      (item) => item['key'] == key,
    );

    if (index >= 0) {
      favoriteVerses.removeAt(index);
    } else {
      favoriteVerses.insert(0, {
        'key': key,
        'book': book,
        'chapter': chapter,
        'verse': verse,
        'text': text,
      });
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _favoritesKey,
      jsonEncode(favoriteVerses),
    );
  }

  static Future<void> removeFavorite(String key) async {
    favoriteVerses.removeWhere(
      (item) => item['key'] == key,
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _favoritesKey,
      jsonEncode(favoriteVerses),
    );
  }

  static Future<void> setFontSize(double value) async {
    readingFontSize = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _fontSizeKey,
      value,
    );
  }

  static Future<void> setWordSpacing(double value) async {
    readingWordSpacing = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _wordSpacingKey,
      value,
    );
  }

  static Future<void> setLineHeight(double value) async {
    readingLineHeight = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      _lineHeightKey,
      value,
    );
  }

  static Future<void> setReadingTheme(String value) async {
    readingTheme = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _readingThemeKey,
      value,
    );
  }

  static Future<void> setConnectedTextMode(bool value) async {
    connectedTextMode = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _displayModeKey,
      value,
    );
  }

  static Future<void> setDarkMode(bool value) async {
    darkMode = value;
    darkModeNotifier.value = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _darkModeKey,
      value,
    );
  }

  static Future<void> setCopticTheme(bool value) async {
    copticTheme = value;
    copticThemeNotifier.value = value;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _copticThemeKey,
      value,
    );
  }

  static Future<void> setDailyVerseNotificationEnabled(bool value) async {
    dailyVerseNotificationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyVerseNotifEnabledKey, value);
  }

  static Future<void> setDailyVerseNotificationTime(int hour, int minute) async {
    dailyVerseNotificationHour = hour;
    dailyVerseNotificationMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyVerseNotifHourKey, hour);
    await prefs.setInt(_dailyVerseNotifMinuteKey, minute);
  }

  static Future<void> setAppFontSizeScale(double value) async {
    appFontSizeScale = value;
    appFontSizeNotifier.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_appFontSizeKey, value);
  }

  static Future<void> setBibleFontFamily(String value) async {
    bibleFontFamily = value;
    bibleFontNotifier.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bibleFontKey, value);
  }

  static String get activeCommentator {
    if (preferredCommentator == 'last') {
      return lastUsedCommentator == 'tadros' ? 'tadros' : 'fikry';
    }
    return preferredCommentator == 'tadros' ? 'tadros' : 'fikry';
  }

  static Future<void> setPreferredCommentator(String value) async {
    preferredCommentator = value;
    commentatorNotifier.value = activeCommentator;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferredCommentatorKey, value);
  }

  static Future<void> setLastUsedCommentator(String value) async {
    final normalized = value == 'tadros' ? 'tadros' : 'fikry';
    lastUsedCommentator = normalized;
    commentatorNotifier.value = activeCommentator;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUsedCommentatorKey, normalized);
  }

  static TextStyle getBibleTextStyle({
    double? fontSize,
    double? height,
    double? wordSpacing,
    Color? color,
    FontWeight? fontWeight,
    TextDecoration? decoration,
  }) {
    return getSpecificBibleTextStyle(
      bibleFontFamily,
      fontSize: fontSize,
      height: height,
      wordSpacing: wordSpacing,
      color: color,
      fontWeight: fontWeight,
      decoration: decoration,
    );
  }

  static TextStyle getSpecificBibleTextStyle(
    String fontId, {
    double? fontSize,
    double? height,
    double? wordSpacing,
    Color? color,
    FontWeight? fontWeight,
    TextDecoration? decoration,
  }) {
    switch (fontId) {
      case 'cairo':
        return TextStyle(
          fontFamily: 'Cairo',
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'scheherazade':
        return TextStyle(
          fontFamily: 'ScheherazadeNew',
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'almarai':
        return GoogleFonts.almarai(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'tajawal':
        return GoogleFonts.tajawal(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'noto_naskh':
        return GoogleFonts.notoNaskhArabic(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'el_messiri':
        return GoogleFonts.elMessiri(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'changa':
        return GoogleFonts.changa(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'aref_ruqaa':
        return GoogleFonts.arefRuqaa(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'system':
        return TextStyle(
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
      case 'amiri':
      default:
        return TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          height: height,
          wordSpacing: wordSpacing,
          color: color,
          fontWeight: fontWeight,
          decoration: decoration,
        );
    }
  }

  // =====================================================
  // VERSE HIGHLIGHTS (أقلام الفسفور)
  // =====================================================

  static String highlightKey(String book, int chapter, int verse) =>
      '$book|$chapter|$verse';

  static int? getHighlight(String book, int chapter, int verse) {
    return verseHighlights[highlightKey(book, chapter, verse)];
  }

  static Future<void> setHighlight(
    String book,
    int chapter,
    int verse,
    int? colorValue, {
    String? text,
  }) async {
    final key = highlightKey(book, chapter, verse);
    if (colorValue == null) {
      verseHighlights.remove(key);
      highlightedVerses.removeWhere((item) => item['key'] == key);
    } else {
      verseHighlights[key] = colorValue;
      String verseText = text ?? '';
      if (verseText.isEmpty) {
        final chVerses = BibleTextService.getChapterVerses(book, chapter);
        if (verse - 1 >= 0 && verse - 1 < chVerses.length) {
          verseText = chVerses[verse - 1];
        }
      }
      final index = highlightedVerses.indexWhere((item) => item['key'] == key);
      if (index >= 0) {
        highlightedVerses[index]['color'] = colorValue;
        if (verseText.isNotEmpty) {
          highlightedVerses[index]['text'] = verseText;
        }
      } else {
        highlightedVerses.insert(0, {
          'key': key,
          'book': book,
          'chapter': chapter,
          'verse': verse,
          'text': verseText,
          'color': colorValue,
          'date': DateTime.now().toIso8601String(),
        });
      }
    }
    await _saveHighlights();
    await _saveHighlightedVerses();
  }

  static Future<void> setMultipleHighlights(
    String book,
    int chapter,
    Iterable<int> verses,
    int? colorValue, {
    Map<int, String>? verseTexts,
  }) async {
    for (final v in verses) {
      final key = highlightKey(book, chapter, v);
      if (colorValue == null) {
        verseHighlights.remove(key);
        highlightedVerses.removeWhere((item) => item['key'] == key);
      } else {
        verseHighlights[key] = colorValue;
        String text = verseTexts?[v] ?? '';
        if (text.isEmpty) {
          final chVerses = BibleTextService.getChapterVerses(book, chapter);
          if (v - 1 >= 0 && v - 1 < chVerses.length) {
            text = chVerses[v - 1];
          }
        }
        final index = highlightedVerses.indexWhere((item) => item['key'] == key);
        if (index >= 0) {
          highlightedVerses[index]['color'] = colorValue;
          if (text.isNotEmpty) {
            highlightedVerses[index]['text'] = text;
          }
        } else {
          highlightedVerses.insert(0, {
            'key': key,
            'book': book,
            'chapter': chapter,
            'verse': v,
            'text': text,
            'color': colorValue,
            'date': DateTime.now().toIso8601String(),
          });
        }
      }
    }
    await _saveHighlights();
    await _saveHighlightedVerses();
  }

  static Future<void> removeHighlight(String book, int chapter, int verse) async {
    final key = highlightKey(book, chapter, verse);
    verseHighlights.remove(key);
    highlightedVerses.removeWhere((item) => item['key'] == key);
    await _saveHighlights();
    await _saveHighlightedVerses();
  }

  static Future<void> _saveHighlights() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_highlightsKey, jsonEncode(verseHighlights));
  }

  static Future<void> _saveHighlightedVerses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_highlightedVersesKey, jsonEncode(highlightedVerses));
  }

  // =====================================================
  // USER PERSONAL MEDITATIONS (دفتر التأملات الروحية)
  // =====================================================

  static Future<void> saveUserMeditation(Meditation med) async {
    final index = userMeditations.indexWhere((m) => m.id == med.id);
    if (index >= 0) {
      userMeditations[index] = med;
    } else {
      userMeditations.insert(0, med);
    }
    await _saveUserMeditations();
  }

  static Future<void> deleteUserMeditation(String id) async {
    userMeditations.removeWhere((m) => m.id == id);
    await _saveUserMeditations();
  }

  static Future<void> _saveUserMeditations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = userMeditations.map((m) => m.toJson()).toList();
    await prefs.setString(_userMeditationsKey, jsonEncode(jsonList));
  }

  // =====================================================
  // BIBLE PHARMACY (صيدلية الآيات والمشاعر)
  // =====================================================

  static String pharmacyVerseKey(String book, int chapter, String reference) =>
      '$book|$chapter|$reference';

  static String getPharmacyNote(
    String book,
    int chapter,
    String reference,
    String defaultNote,
  ) {
    final key = pharmacyVerseKey(book, chapter, reference);
    return pharmacyNotesOverrides[key] ?? defaultNote;
  }

  static Future<void> setPharmacyNote(
    String book,
    int chapter,
    String reference,
    String newNote,
  ) async {
    final key = pharmacyVerseKey(book, chapter, reference);
    pharmacyNotesOverrides[key] = newNote;

    final userIdx = userPharmacyVerses.indexWhere(
      (v) =>
          v.bookName == book &&
          v.chapterNumber == chapter &&
          v.reference == reference,
    );
    if (userIdx >= 0) {
      userPharmacyVerses[userIdx] =
          userPharmacyVerses[userIdx].copyWith(reflectionNote: newNote);
      await _saveUserPharmacyVerses();
    }

    await _savePharmacyNotesOverrides();
  }

  static Future<void> addUserPharmacyVerse(PharmacyVerse verse) async {
    final existingIdx = userPharmacyVerses.indexWhere((v) => v.id == verse.id);
    if (existingIdx >= 0) {
      userPharmacyVerses[existingIdx] = verse;
    } else {
      userPharmacyVerses.insert(0, verse);
    }
    _saveUserPharmacyVerses();
  }

  static Future<void> deleteUserPharmacyVerse(String id) async {
    userPharmacyVerses.removeWhere((v) => v.id == id);
    _saveUserPharmacyVerses();
  }

  static List<PharmacyCategory>? _cachedAllCategories;

  static List<PharmacyCategory> getAllPharmacyCategories() {
    _cachedAllCategories ??= [
      ...BiblePharmacyData.categories,
      ...customPharmacyCategories,
    ];
    return _cachedAllCategories!;
  }

  static int getVersesCountForCategory(String categoryId) {
    int count = 0;
    for (final c in BiblePharmacyData.categories) {
      if (c.id == categoryId) {
        count += c.verses.length;
        break;
      }
    }
    for (final c in customPharmacyCategories) {
      if (c.id == categoryId) {
        count += c.verses.length;
        break;
      }
    }
    for (final v in userPharmacyVerses) {
      if (v.categoryId == categoryId) {
        count++;
      }
    }
    return count;
  }

  static Future<PharmacyCategory> addCustomPharmacyCategory({
    required String title,
    required String emoji,
    String subtitle = 'شعور مخصص',
  }) async {
    final newCat = PharmacyCategory(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      emoji: emoji,
      verses: const [],
      isCustom: true,
    );
    customPharmacyCategories.add(newCat);
    _cachedAllCategories = null;
    _saveCustomPharmacyCategories();
    return newCat;
  }

  static Future<void> deleteCustomPharmacyCategory(String id) async {
    customPharmacyCategories.removeWhere((c) => c.id == id);
    userPharmacyVerses.removeWhere((v) => v.categoryId == id);
    _cachedAllCategories = null;
    _saveCustomPharmacyCategories();
    _saveUserPharmacyVerses();
  }

  static Future<void> _saveCustomPharmacyCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final list = customPharmacyCategories.map((c) => c.toJson()).toList();
    await prefs.setString(_customCategoriesKey, jsonEncode(list));
  }

  static List<PharmacyVerse> getVersesForCategory(String categoryId) {
    final allCats = getAllPharmacyCategories();
    final cat = allCats.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => const PharmacyCategory(
        id: '',
        title: '',
        subtitle: '',
        emoji: '',
        verses: [],
      ),
    );

    final list = cat.verses.map((v) {
      final overrideNote = getPharmacyNote(
        v.bookName,
        v.chapterNumber,
        v.reference,
        v.reflectionNote,
      );
      return v.copyWith(reflectionNote: overrideNote);
    }).toList();

    final userList =
        userPharmacyVerses.where((v) => v.categoryId == categoryId).map((v) {
      final overrideNote = getPharmacyNote(
        v.bookName,
        v.chapterNumber,
        v.reference,
        v.reflectionNote,
      );
      return v.copyWith(reflectionNote: overrideNote);
    }).toList();

    list.addAll(userList);
    return list;
  }

  static Future<void> _saveUserPharmacyVerses() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = userPharmacyVerses.map((v) => v.toJson()).toList();
    await prefs.setString(_userPharmacyVersesKey, jsonEncode(jsonList));
  }

  static Future<void> _savePharmacyNotesOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pharmacyNotesKey, jsonEncode(pharmacyNotesOverrides));
  }
}
