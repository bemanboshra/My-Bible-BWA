import 'dart:convert';
import 'dart:io';

import 'package:bible_tracker/screens/reading_screen.dart';
import 'package:bible_tracker/services/app_data.dart';
import 'package:bible_tracker/services/bible_text_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _stripArabicDiacritics(String input) {
  return input
      .replaceAll(RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Psalm titles data & service', () {
    test('psalm_titles.json contains 116 titles and clean Psalm verse 1s', () async {
      final titlesFile = File('assets/data/psalm_titles.json');
      final bibleFile = File('assets/data/bible_text.json');

      expect(await titlesFile.exists(), isTrue);
      expect(await bibleFile.exists(), isTrue);

      final titlesJson = jsonDecode(await titlesFile.readAsString()) as Map<String, dynamic>;
      final psalmTitles = Map<String, dynamic>.from(titlesJson['المزامير'] as Map);
      expect(psalmTitles.length, 116);

      final bibleJson = jsonDecode(await bibleFile.readAsString()) as Map<String, dynamic>;
      final psalms = Map<String, dynamic>.from(bibleJson['المزامير'] as Map);
      expect(psalms.length, 150);

      final forbiddenPrefixes = RegExp(
        r'^(لامام|مزمور|شجويه|مذهبه|صلاه|لداود|لسليمان|تسبيحه|قصيده|ترنيمه|لبني قورح)',
      );

      for (int i = 1; i <= 150; i++) {
        final verses = List<String>.from(psalms['$i'] as List);
        expect(verses, isNotEmpty, reason: 'Psalm $i should have verses');
        final normalizedV1 = _stripArabicDiacritics(verses.first).trim();
        expect(
          forbiddenPrefixes.hasMatch(normalizedV1),
          isFalse,
          reason: 'Psalm $i verse 1 still starts with a title: ${verses.first}',
        );
      }

      psalmTitles.forEach((key, value) {
        final num = int.tryParse(key);
        expect(num, isNotNull);
        expect(num, inInclusiveRange(1, 150));
        expect(value.toString().trim(), isNotEmpty);
      });

      // Verify Sirach 51:1 was left untouched as requested.
      final sirachFile = File('assets/data/canonical_books/sirach.json');
      final sirachJson = jsonDecode(await sirachFile.readAsString()) as Map<String, dynamic>;
      final sirach51 = List<String>.from((sirachJson['يشوع بن سيراخ'] as Map)['51'] as List);
      expect(sirach51.first.startsWith('صلاة يشوع بن سيراخ'), isTrue);
    });

    test('BibleTextService exposes separated titles and searches them cleanly', () async {
      await BibleTextService.loadBibleData();

      expect(
        BibleTextService.getChapterTitle('المزامير', 3),
        'مَزْمُورٌ لِدَاوُدَ حِينَمَا هَرَبَ مِنْ وَجْهِ أَبْشَالُومَ ٱبْنِهِ',
      );
      expect(
        BibleTextService.getChapterVerses('المزامير', 3).first,
        'يَارَبُّ، مَا أَكْثَرَ مُضَايِقِيَّ! كَثِيرُونَ قَائِمُونَ عَلَيَّ.',
      );

      expect(BibleTextService.getChapterTitle('المزامير', 1), isNull);
      expect(BibleTextService.getChapterTitle('المزامير', 120), 'تَرْنِيمَةُ ٱلْمَصَاعِدِ');
      expect(
        BibleTextService.getChapterVerses('المزامير', 120).first,
        'إِلَى ٱلرَّبِّ فِي ضِيْقِي صَرَخْتُ فَٱسْتَجَابَ لِي.',
      );

      final titleResults = await BibleTextService.searchAll('ترنيمة المصاعد');
      expect(titleResults.any((r) => r.isTitle && r.bookName == 'المزامير' && r.chapter == 120), isTrue);
    });
  });

  group('ReadingScreen Psalm title rendering', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      AppData.copticTheme = false;
      AppData.readingTheme = 'app_dark';
      AppData.bibleFontFamily = 'amiri';
      AppData.connectedTextMode = false;
    });

    testWidgets('renders Psalm title on its own line in separate verses mode', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ReadingScreen(bookName: 'المزامير', chapterNumber: 3),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('المزامير 3'), findsOneWidget);
      expect(
        find.text('مَزْمُورٌ لِدَاوُدَ حِينَمَا هَرَبَ مِنْ وَجْهِ أَبْشَالُومَ ٱبْنِهِ'),
        findsOneWidget,
      );
      expect(
        find.textContaining('1   يَارَبُّ، مَا أَكْثَرَ مُضَايِقِيَّ!'),
        findsOneWidget,
      );
    });

    testWidgets('renders Psalm title on its own line in connected text mode', (tester) async {
      AppData.connectedTextMode = true;

      await tester.pumpWidget(
        const MaterialApp(
          home: ReadingScreen(bookName: 'المزامير', chapterNumber: 120),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('المزامير 120'), findsOneWidget);
      expect(find.text('تَرْنِيمَةُ ٱلْمَصَاعِدِ'), findsOneWidget);

      final richTextWidgets = tester.widgetList<RichText>(find.byType(RichText));
      final hasCleanVerse1 = richTextWidgets.any(
        (rt) => rt.text.toPlainText().startsWith('1 إِلَى ٱلرَّبِّ فِي ضِيْقِي صَرَخْتُ'),
      );
      expect(hasCleanVerse1, isTrue);
    });

    testWidgets('does not render title container when Psalm has no title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ReadingScreen(bookName: 'المزامير', chapterNumber: 1),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('المزامير 1'), findsOneWidget);
      expect(
        find.textContaining('1   طُوبَى لِلرَّجُلِ ٱلَّذِي لَمْ يَسْلُكْ'),
        findsOneWidget,
      );
    });
  });
}
