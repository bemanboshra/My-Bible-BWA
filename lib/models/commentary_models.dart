enum CommentaryBlockType {
  heading,
  verseText,
  paragraph,
  quote,
}

class CommentaryLink {
  final String text;
  final String? book;
  final int? chapter;
  final String? anchor;
  final int? verse;
  final String? url;

  const CommentaryLink({
    required this.text,
    this.book,
    this.chapter,
    this.anchor,
    this.verse,
    this.url,
  });

  factory CommentaryLink.fromJson(Map<String, dynamic> json) {
    return CommentaryLink(
      text: json['text'] as String? ?? '',
      book: json['book'] as String?,
      chapter: json['chapter'] as int?,
      anchor: json['anchor'] as String?,
      verse: json['verse'] as int?,
      url: json['href'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    if (book != null) 'book': book,
    if (chapter != null) 'chapter': chapter,
    if (anchor != null) 'anchor': anchor,
    if (verse != null) 'verse': verse,
    if (url != null) 'href': url,
  };
}

class CommentaryBlock {
  final CommentaryBlockType type;
  final List<int> verses;
  final String? author;
  final String text;
  final List<String> anchors;
  final List<CommentaryLink> links;

  const CommentaryBlock({
    required this.type,
    this.verses = const [],
    this.author,
    required this.text,
    this.anchors = const [],
    this.links = const [],
  });

  factory CommentaryBlock.fromJson(Map<String, dynamic> json) {
    final t = json['t'] as String? ?? 'p';
    final CommentaryBlockType blockType;
    switch (t) {
      case 'h':
        blockType = CommentaryBlockType.heading;
        break;
      case 'v':
        blockType = CommentaryBlockType.verseText;
        break;
      case 'q':
        blockType = CommentaryBlockType.quote;
        break;
      case 'p':
      default:
        blockType = CommentaryBlockType.paragraph;
        break;
    }

    final rawVerses = json['v'];
    final List<int> versesList = rawVerses is List
        ? rawVerses
            .map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
            .where((v) => v > 0)
            .toList()
        : const [];

    final rawAnchors = json['anchors'];
    final List<String> anchorsList = rawAnchors is List
        ? rawAnchors.map((e) => e.toString().trim()).where((a) => a.isNotEmpty).toList()
        : const [];

    final rawLinks = json['links'];
    final List<CommentaryLink> linksList = rawLinks is List
        ? rawLinks
            .whereType<Map>()
            .map((e) => CommentaryLink.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [];

    return CommentaryBlock(
      type: blockType,
      verses: versesList,
      author: json['by'] as String?,
      text: (json['x'] as String? ?? '').trim(),
      anchors: anchorsList,
      links: linksList,
    );
  }
}

class CommentarySection {
  final String title;
  final List<CommentaryBlock> blocks;

  CommentaryBlock? get firstBlock =>
      blocks.isNotEmpty ? blocks.first : null;

  const CommentarySection({
    required this.title,
    required this.blocks,
  });

  factory CommentarySection.fromJson(Map<String, dynamic> json) {
    final rawBlocks = json['blocks'] as List? ?? const [];
    final blocks = <CommentaryBlock>[];
    for (final item in rawBlocks) {
      if (item is Map<String, dynamic>) {
        final b = CommentaryBlock.fromJson(item);
        if (b.text.isNotEmpty) blocks.add(b);
      } else if (item is Map) {
        final b = CommentaryBlock.fromJson(Map<String, dynamic>.from(item));
        if (b.text.isNotEmpty) blocks.add(b);
      }
    }
    return CommentarySection(
      title: (json['title'] as String? ?? '').trim(),
      blocks: blocks,
    );
  }
}

class BookCommentary {
  final String author;
  final String book;
  final CommentarySection? intro;
  final Map<int, CommentarySection> chapters;

  const BookCommentary({
    required this.author,
    required this.book,
    this.intro,
    required this.chapters,
  });

  factory BookCommentary.fromJson(Map<String, dynamic> json) {
    CommentarySection? intro;
    if (json['intro'] is Map) {
      intro = CommentarySection.fromJson(
        Map<String, dynamic>.from(json['intro'] as Map),
      );
    }

    final chapters = <int, CommentarySection>{};
    if (json['chapters'] is Map) {
      final rawChapters = json['chapters'] as Map;
      rawChapters.forEach((key, val) {
        final chNum = int.tryParse(key.toString());
        if (chNum != null && val is Map) {
          chapters[chNum] = CommentarySection.fromJson(
            Map<String, dynamic>.from(val),
          );
        }
      });
    }

    return BookCommentary(
      author: json['author'] as String? ?? '',
      book: json['book'] as String? ?? '',
      intro: intro,
      chapters: chapters,
    );
  }
}

class BookOutlineItem {
  final String range;
  final String title;

  const BookOutlineItem({
    required this.range,
    required this.title,
  });

  factory BookOutlineItem.fromJson(Map<String, dynamic> json) {
    return BookOutlineItem(
      range: (json['range'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
    );
  }
}

class BookIntro {
  final String bookName;
  final String author;
  final String date;
  final String purpose;
  final String keyVerse;
  final String keyVerseRef;
  final List<BookOutlineItem> outline;

  const BookIntro({
    required this.bookName,
    required this.author,
    required this.date,
    required this.purpose,
    required this.keyVerse,
    required this.keyVerseRef,
    required this.outline,
  });

  factory BookIntro.fromJson(String bookName, Map<String, dynamic> json) {
    final rawOutline = json['outline'] as List? ?? const [];
    final items = <BookOutlineItem>[];
    for (final e in rawOutline) {
      if (e is Map) {
        items.add(BookOutlineItem.fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return BookIntro(
      bookName: bookName,
      author: (json['author'] as String? ?? '').trim(),
      date: (json['date'] as String? ?? '').trim(),
      purpose: (json['purpose'] as String? ?? '').trim(),
      keyVerse: (json['keyVerse'] as String? ?? '').trim(),
      keyVerseRef: (json['keyVerseRef'] as String? ?? '').trim(),
      outline: items,
    );
  }
}

