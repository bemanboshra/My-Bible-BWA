import '../models/bible_book.dart';

// =====================================================
// DEUTEROCANONICAL / SECOND CANON BOOKS
// =====================================================

const List<BibleBook> canonicalBooks = [
  BibleBook(name: 'طوبيا', chapters: 14),
  BibleBook(name: 'يهوديت', chapters: 16),
  BibleBook(
    name: 'تتمة أستير',
    chapters: 7,
    chapterNumbers: [10, 11, 12, 13, 14, 15, 16],
  ),
  BibleBook(name: 'الحكمة', chapters: 19),
  BibleBook(name: 'يشوع بن سيراخ', chapters: 51),
  BibleBook(name: 'باروخ', chapters: 6),
  BibleBook(
    name: 'تتمة دانيال',
    chapterNumbers: [3, 13, 14],
    chapters: 3,
  ),
  BibleBook(name: 'المكابيين الأول', chapters: 16),
  BibleBook(name: 'المكابيين الثاني', chapters: 15),
  BibleBook(name: 'المزمور 151', chapters: 1),
];