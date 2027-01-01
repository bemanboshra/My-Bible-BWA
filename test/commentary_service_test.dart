import 'dart:convert';
import 'dart:io';

import 'package:bible_tracker/models/commentary_models.dart';
import 'package:bible_tracker/services/commentary_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Commentary models & verse extraction', () {
    test('BookCommentary parses chapters, intro and quote blocks', () {
      final book = BookCommentary.fromJson({
        'author': 'tadros',
        'book': 'التكوين',
        'intro': {
          'title': 'مقدمة',
          'blocks': [
            {'t': 'h', 'x': 'كاتب السفر'},
            {'t': 'p', 'x': 'موسى النبي'},
          ],
        },
        'chapters': {
          '1': {
            'title': 'الإصحاح الأول',
            'blocks': [
              {'t': 'h', 'x': 'مقدمة الإصحاح'},
              {'t': 'p', 'x': 'حديث عن الخلق'},
              {'t': 'v', 'v': [1], 'x': 'في البدء خلق الله'},
              {'t': 'p', 'v': [1], 'x': 'تفسير الآية الأولى'},
              {
                't': 'q',
                'v': [1],
                'by': 'القديس باسيليوس',
                'x': 'البدء هو نقطة الانطلاق',
              },
              {'t': 'p', 'v': [3, 4], 'x': 'ليكن نور'},
            ],
          },
        },
      });

      expect(book.intro?.title, 'مقدمة');
      expect(book.intro?.blocks.length, 2);
      final ch1 = CommentaryService.getChapterSection(book, 'التكوين', 1);
      expect(ch1, isNotNull);
      expect(ch1!.blocks.length, 6);

      final exact1 = CommentaryService.extractVerseBlocks(ch1, [1]);
      expect(exact1.isExact, isTrue);
      expect(exact1.blocks.any((b) => b.type == CommentaryBlockType.quote), isTrue);

      final exact3 = CommentaryService.extractVerseBlocks(ch1, [3]);
      expect(exact3.isExact, isTrue);
      expect(exact3.blocks.last.text, 'ليكن نور');

      // Fallback when asking for verse 5 which belongs under anchor 3
      final fallback5 = CommentaryService.extractVerseBlocks(ch1, [5]);
      expect(fallback5.isExact, isFalse);
      expect(fallback5.matchedVerses, containsAll([3, 4]));
    });

    test('Author availability respects canonical book coverage', () {
      expect(CommentaryService.isAvailable('fikry', 'باروخ'), isTrue);
      expect(CommentaryService.isAvailable('tadros', 'باروخ'), isFalse);
      expect(CommentaryService.fallbackAuthorFor('tadros', 'باروخ'), 'fikry');
      expect(CommentaryService.isAvailable('tadros', 'طوبيا'), isTrue);
      expect(CommentaryService.isAvailable('tadros', 'المزمور 151'), isTrue);
    });

    test('Offline book_intros.json contains all 76 entries with key verses', () async {
      final file = File('assets/data/commentary/book_intros.json');
      expect(await file.exists(), isTrue);
      final decoded = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      expect(decoded.length, 76);
      decoded.forEach((bookName, val) {
        final intro = BookIntro.fromJson(
          bookName,
          Map<String, dynamic>.from(val as Map),
        );
        expect(intro.author, isNotEmpty, reason: 'author missing for $bookName');
        expect(intro.date, isNotEmpty, reason: 'date missing for $bookName');
        expect(intro.purpose, isNotEmpty, reason: 'purpose missing for $bookName');
        expect(intro.keyVerse, isNotEmpty, reason: 'keyVerse missing for $bookName');
        expect(intro.outline, isNotEmpty, reason: 'outline missing for $bookName');
      });
    });
  });
}

