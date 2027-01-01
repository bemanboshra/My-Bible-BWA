class BibleBook {
  final String name;
  final int chapters;
  final List<int>? chapterNumbers;

  const BibleBook({
    required this.name,
    required this.chapters,
    this.chapterNumbers,
  });

  List<int> get availableChapters =>
      chapterNumbers ??
      List<int>.generate(
        chapters,
        (index) => index + 1,
      );
}