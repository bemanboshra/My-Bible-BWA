import 'package:flutter_test/flutter_test.dart';
import 'package:bible_tracker/services/bible_citation_parser.dart';

void main() {
  group('BibleCitationParser Tests', () {
    test('Parses Mark 9 parallel pointers to Matthew', () {
      const text1 = 'الآيات (مر 1:9) في كتاب إنجيل متى (مت28:16‌)';
      final c1 = BibleCitationParser.extractCitations(
        text1,
        currentBook: 'مرقس',
        currentChapter: 9,
        excludeCurrent: true,
      );
      expect(c1.length, 1);
      expect(c1[0].bookName, 'متى');
      expect(c1[0].chapter, 16);
      expect(c1[0].startVerse, 28);

      const text2 = 'الآيات (مر 2:9-8): في كتاب إنجيل متى (مت1:17-8‌)';
      final c2 = BibleCitationParser.extractCitations(
        text2,
        currentBook: 'مرقس',
        currentChapter: 9,
        excludeCurrent: true,
      );
      expect(c2.length, 1);
      expect(c2[0].bookName, 'متى');
      expect(c2[0].chapter, 17);
      expect(c2[0].startVerse, 1);
      expect(c2[0].endVerse, 8);

      const text3 = 'الآيات (مر 9: 38-41): في كتاب إنجيل متى (مت 18‌)';
      final c3 = BibleCitationParser.extractCitations(
        text3,
        currentBook: 'مرقس',
        currentChapter: 9,
        excludeCurrent: true,
      );
      expect(c3.length, 1);
      expect(c3[0].bookName, 'متى');
      expect(c3[0].chapter, 18);
      expect(c3[0].startVerse, 1);

      const text4 = 'في كتاب إنجيل متى بعد تفسير آيات (مت18: 11-14‌)';
      final c4 = BibleCitationParser.extractCitations(
        text4,
        currentBook: 'مرقس',
        currentChapter: 9,
        excludeCurrent: true,
      );
      expect(c4.length, 1);
      expect(c4[0].bookName, 'متى');
      expect(c4[0].chapter, 18);
      expect(c4[0].startVerse, 11);
      expect(c4[0].endVerse, 14);
    });

    test('Parses multiple synoptic citations in Mark 11', () {
      const text =
          'مر 11: 1-11 ← دخول المسيح أورشليم في موكب عظيم (مت1:21-11+ مر1:11-11+ لو29:19-44+ يو12:12-19‌) + آية 11';
      final citations = BibleCitationParser.extractCitations(
        text,
        currentBook: 'مرقس',
        currentChapter: 11,
        excludeCurrent: true,
      );
      // Excludes current (مرقس 11), keeps متى 21, لوقا 19, يوحنا 12
      expect(citations.length, 3);
      expect(citations[0].bookName, 'متى');
      expect(citations[0].chapter, 21);
      expect(citations[0].startVerse, 1);
      expect(citations[0].endVerse, 11);

      expect(citations[1].bookName, 'لوقا');
      expect(citations[1].chapter, 19);
      expect(citations[1].startVerse, 29);
      expect(citations[1].endVerse, 44);

      expect(citations[2].bookName, 'يوحنا');
      expect(citations[2].chapter, 12);
      expect(citations[2].startVerse, 12);
      expect(citations[2].endVerse, 19);
    });

    test('Parses Mark 10 Jericho blind men reference', () {
      const text = 'الآيات (مر 46:10-52): في كتاب إنجيل متى (مت29:20-34‌)';
      final citations = BibleCitationParser.extractCitations(
        text,
        currentBook: 'مرقس',
        currentChapter: 10,
        excludeCurrent: true,
      );
      expect(citations.length, 1);
      expect(citations[0].bookName, 'متى');
      expect(citations[0].chapter, 20);
      expect(citations[0].startVerse, 29);
      expect(citations[0].endVerse, 34);
    });
  });
}
