class FatherSaying {
  final String id;
  final String saintName;
  final String saintTitle;
  final String saying;
  final String topic;
  final String? relatedVerse;
  final String? bookName;
  final int? chapterNumber;

  const FatherSaying({
    required this.id,
    required this.saintName,
    required this.saintTitle,
    required this.saying,
    required this.topic,
    this.relatedVerse,
    this.bookName,
    this.chapterNumber,
  });
}

