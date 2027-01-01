class PlanReading {
  final String book;
  final int chapter;

  const PlanReading({
    required this.book,
    required this.chapter,
  });

  Map<String, dynamic> toJson() => {
        'book': book,
        'chapter': chapter,
      };

  factory PlanReading.fromJson(Map<String, dynamic> json) => PlanReading(
        book: json['book'] as String,
        chapter: json['chapter'] as int,
      );
}

class PlanDay {
  final int dayNumber;
  final List<PlanReading> readings;
  final String? customTitle;

  const PlanDay({
    required this.dayNumber,
    required this.readings,
    this.customTitle,
  });

  Map<String, dynamic> toJson() => {
        'dayNumber': dayNumber,
        'readings': readings.map((r) => r.toJson()).toList(),
        if (customTitle != null) 'customTitle': customTitle,
      };

  factory PlanDay.fromJson(Map<String, dynamic> json) => PlanDay(
        dayNumber: json['dayNumber'] as int,
        readings: (json['readings'] as List<dynamic>)
            .map((e) => PlanReading.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        customTitle: json['customTitle'] as String?,
      );

  String get summary {
    if (customTitle != null && customTitle!.isNotEmpty) {
      return customTitle!;
    }
    if (readings.isEmpty) return 'يوم راحة وتأمل';

    final bookGroups = <String, List<int>>{};
    for (final r in readings) {
      bookGroups.putIfAbsent(r.book, () => []).add(r.chapter);
    }

    return bookGroups.entries.map((entry) {
      final book = entry.key;
      final chs = entry.value;
      if (chs.length == 1) {
        return '$book ${chs.first}';
      }
      return '$book ${chs.first} - ${chs.last}';
    }).join(' • ');
  }
}

class ReadingPlan {
  final String id;
  final String title;
  final String description;
  final int totalDays;
  final List<PlanDay> days;
  final bool isCustom;

  const ReadingPlan({
    required this.id,
    required this.title,
    required this.description,
    required this.totalDays,
    required this.days,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'totalDays': totalDays,
        'isCustom': isCustom,
        'days': days.map((d) => d.toJson()).toList(),
      };

  factory ReadingPlan.fromJson(Map<String, dynamic> json) => ReadingPlan(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        totalDays: json['totalDays'] as int,
        isCustom: json['isCustom'] as bool? ?? false,
        days: (json['days'] as List<dynamic>)
            .map((e) => PlanDay.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

