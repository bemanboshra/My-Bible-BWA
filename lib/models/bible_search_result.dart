class BibleSearchResult {
  final String bookName;
  final int chapter;
  final int verse;
  final String text;
  final bool isTitle;

  const BibleSearchResult({
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
    this.isTitle = false,
  });
}