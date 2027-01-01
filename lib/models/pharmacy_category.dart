class PharmacyVerse {
  final String id;
  final String verse;
  final String reference;
  final String bookName;
  final int chapterNumber;
  final String reflectionNote;
  final bool isUserAdded;
  final String? categoryId;

  const PharmacyVerse({
    this.id = '',
    required this.verse,
    required this.reference,
    required this.bookName,
    required this.chapterNumber,
    required this.reflectionNote,
    this.isUserAdded = false,
    this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'verse': verse,
        'reference': reference,
        'bookName': bookName,
        'chapterNumber': chapterNumber,
        'reflectionNote': reflectionNote,
        'isUserAdded': isUserAdded,
        'categoryId': categoryId,
      };

  factory PharmacyVerse.fromJson(Map<String, dynamic> json) => PharmacyVerse(
        id: json['id'] as String? ?? '',
        verse: json['verse'] as String? ?? '',
        reference: json['reference'] as String? ?? '',
        bookName: json['bookName'] as String? ?? '',
        chapterNumber: json['chapterNumber'] as int? ?? 1,
        reflectionNote: json['reflectionNote'] as String? ?? '',
        isUserAdded: json['isUserAdded'] as bool? ?? true,
        categoryId: json['categoryId'] as String?,
      );

  PharmacyVerse copyWith({
    String? id,
    String? verse,
    String? reference,
    String? bookName,
    int? chapterNumber,
    String? reflectionNote,
    bool? isUserAdded,
    String? categoryId,
  }) {
    return PharmacyVerse(
      id: id ?? this.id,
      verse: verse ?? this.verse,
      reference: reference ?? this.reference,
      bookName: bookName ?? this.bookName,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      reflectionNote: reflectionNote ?? this.reflectionNote,
      isUserAdded: isUserAdded ?? this.isUserAdded,
      categoryId: categoryId ?? this.categoryId,
    );
  }
}

class PharmacyCategory {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final List<PharmacyVerse> verses;
  final bool isCustom;

  const PharmacyCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.verses,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'emoji': emoji,
        'isCustom': isCustom,
      };

  factory PharmacyCategory.fromJson(Map<String, dynamic> json) =>
      PharmacyCategory(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        emoji: json['emoji'] as String? ?? '❤️',
        verses: const [],
        isCustom: json['isCustom'] as bool? ?? true,
      );
}

