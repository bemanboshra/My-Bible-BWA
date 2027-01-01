class Meditation {
  final String id;
  final String title;
  final String verse;
  final String verseReference;
  final String bookName;
  final int chapterNumber;
  final String content;
  final String prayer;
  final String category;
  final DateTime? createdAt;
  final bool isUserCreated;

  const Meditation({
    required this.id,
    required this.title,
    required this.verse,
    required this.verseReference,
    required this.bookName,
    required this.chapterNumber,
    required this.content,
    required this.prayer,
    required this.category,
    this.createdAt,
    this.isUserCreated = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'verse': verse,
        'verseReference': verseReference,
        'bookName': bookName,
        'chapterNumber': chapterNumber,
        'content': content,
        'prayer': prayer,
        'category': category,
        'createdAt': createdAt?.toIso8601String(),
        'isUserCreated': isUserCreated,
      };

  factory Meditation.fromJson(Map<String, dynamic> json) => Meditation(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        verse: json['verse'] as String? ?? '',
        verseReference: json['verseReference'] as String? ?? '',
        bookName: json['bookName'] as String? ?? '',
        chapterNumber: (json['chapterNumber'] as num?)?.toInt() ?? 1,
        content: json['content'] as String? ?? '',
        prayer: json['prayer'] as String? ?? '',
        category: json['category'] as String? ?? 'عام',
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
        isUserCreated: json['isUserCreated'] as bool? ?? true,
      );

  Meditation copyWith({
    String? id,
    String? title,
    String? verse,
    String? verseReference,
    String? bookName,
    int? chapterNumber,
    String? content,
    String? prayer,
    String? category,
    DateTime? createdAt,
    bool? isUserCreated,
  }) {
    return Meditation(
      id: id ?? this.id,
      title: title ?? this.title,
      verse: verse ?? this.verse,
      verseReference: verseReference ?? this.verseReference,
      bookName: bookName ?? this.bookName,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      content: content ?? this.content,
      prayer: prayer ?? this.prayer,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }
}
