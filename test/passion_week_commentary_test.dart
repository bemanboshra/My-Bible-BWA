import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:bible_tracker/models/commentary_models.dart';
import 'package:bible_tracker/services/commentary_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Passion Week & Gospel Commentaries Verification', () {
    test('passion_resurrection.json.gz loads and parses cleanly with all 25 chapters', () {
      final file = File('assets/data/commentary/fikry/passion_resurrection.json.gz');
      expect(file.existsSync(), isTrue);

      final gzBytes = file.readAsBytesSync();
      final decompressed = gzip.decode(gzBytes);
      final jsonStr = utf8.decode(decompressed);
      final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;

      final book = BookCommentary.fromJson(jsonMap);
      expect(book.author, equals('fikry'));
      expect(book.book, equals('آلام وقيامة المسيح'));
      expect(book.chapters.length, equals(25));

      // Verify Chapter 6 (Monday: cursed fig tree and temple cleansing)
      final ch6 = book.chapters[6];
      expect(ch6, isNotNull);
      expect(ch6!.title, contains('الاثنين'));
      expect(ch6.blocks.isNotEmpty, isTrue);

      // Verify anchor مر_11:_12-14 exists
      final anchorIdx = CommentaryService.findAnchorBlockIndex(ch6, 'مر_11:_12-14');
      expect(anchorIdx, isNonNegative);

      // Verify extracted blocks
      final figTreeBlocks = CommentaryService.extractAnchorBlocks(ch6, 'مر_11:_12-14');
      expect(figTreeBlocks.length, greaterThanOrEqualTo(3));

      // Verify the authentic text is present
      final fullText = figTreeBlocks.map((b) => b.text).join('\n');
      expect(fullText, contains('وَفِي الْغَدِ لَمَّا خَرَجُوا مِنْ بَيْتِ عَنْيَا جَاعَ'));
      expect(fullText, contains('ملاحظات على موضوع التينة'));
      expect(fullText, contains('انتشرت وسط اليهود أيام المسيح أفكار وثنية'));

      // Verify 0 website navigation junk
      expect(fullText, isNot(contains('المسيحية الله')));
      expect(fullText, isNot(contains('فكرة القرآن عن المسيحية')));
      expect(fullText, isNot(contains('تفاسير أسفار الكتاب المقدس')));
    });

    test('Mark 11 commentary has authentic single-event links to Passion Week', () {
      final file = File('assets/data/commentary/fikry/nt_02_mark.json.gz');
      expect(file.existsSync(), isTrue);

      final gzBytes = file.readAsBytesSync();
      final decompressed = gzip.decode(gzBytes);
      final jsonStr = utf8.decode(decompressed);
      final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;

      final book = BookCommentary.fromJson(jsonMap);
      final ch11 = book.chapters[11];
      expect(ch11, isNotNull);

      // Find the block for verses 12-14
      final figBlock = ch11!.blocks.firstWhere((b) => b.verses.contains(12));
      expect(figBlock.verses, equals([12, 13, 14]));
      expect(figBlock.links.isNotEmpty, isTrue);

      final link = figBlock.links.first;
      expect(link.book, equals('آلام وقيامة المسيح'));
      expect(link.chapter, equals(6));
      expect(link.anchor, equals('مر_11:_12-14'));
    });
  });
}
