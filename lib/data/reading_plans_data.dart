import '../models/bible_book.dart';
import '../models/reading_plan.dart';
import 'bible_books.dart';
import 'canonical_books.dart';

class ReadingPlansData {
  static List<ReadingPlan>? _cachedPlans;

  static void clearCache() {
    _cachedPlans = null;
  }

  static List<ReadingPlan> get allPlans {
    _cachedPlans ??= [
      _buildNewTestament90Plan(),
      _buildGospels30Plan(),
      _buildBibleInAYear365Plan(),
      _buildOldTestament180Plan(),
      _buildLaw45Plan(),
      _buildHistory60Plan(),
      _buildPoetry60Plan(),
      _buildMajorProphets45Plan(),
      _buildMinorProphets20Plan(),
      _buildPsalmsAndProverbs40Plan(),
      _buildDeuterocanonical30Plan(),
    ];
    return _cachedPlans!;
  }

  static ReadingPlan get defaultPlan => allPlans.first;

  static ReadingPlan? getPlanById(String id) {
    try {
      return allPlans.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // =========================================================
  // 1. New Testament Plan (90 Days - 260 Chapters)
  // =========================================================
  static ReadingPlan _buildNewTestament90Plan() {
    final allReadings = <PlanReading>[];
    for (final book in newTestamentBooks) {
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 90);

    return ReadingPlan(
      id: 'nt_90_days',
      title: 'خطة العهد الجديد (90 يوماً)',
      description: 'رحلة يومية ممتعة لختم العهد الجديد كاملاً (2-3 أصحاحات يومياً)',
      totalDays: 90,
      days: days,
    );
  }

  // =========================================================
  // 2. The Four Gospels Plan (30 Days - 89 Chapters)
  // =========================================================
  static ReadingPlan _buildGospels30Plan() {
    final gospels = ['متى', 'مرقس', 'لوقا', 'يوحنا'];
    final allReadings = <PlanReading>[];

    for (final bookName in gospels) {
      final book = newTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 30);

    return ReadingPlan(
      id: 'gospels_30_days',
      title: 'خطة الأناجيل الأربعة (30 يوماً)',
      description: 'تعايش مع حياة وكلمات السيد المسيح في شهر واحد (3 أصحاحات يومياً)',
      totalDays: 30,
      days: days,
    );
  }

  // =========================================================
  // 3. Bible in a Year (365 Days - 1,189 Chapters)
  // =========================================================
  static ReadingPlan _buildBibleInAYear365Plan() {
    final otReadings = <PlanReading>[];
    for (final book in oldTestamentBooks) {
      for (int ch = 1; ch <= book.chapters; ch++) {
        otReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final ntReadings = <PlanReading>[];
    for (final book in newTestamentBooks) {
      for (int ch = 1; ch <= book.chapters; ch++) {
        ntReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final otDays = _distributeReadingsIntoDays(otReadings, 365);
    final ntDays = _distributeReadingsIntoDays(ntReadings, 365);

    final days = <PlanDay>[];
    for (int i = 0; i < 365; i++) {
      final combined = <PlanReading>[
        ...otDays[i].readings,
        ...ntDays[i].readings,
      ];
      days.add(
        PlanDay(
          dayNumber: i + 1,
          readings: combined,
        ),
      );
    }

    return ReadingPlan(
      id: 'bible_in_a_year_365',
      title: 'الكتاب المقدس في سنة (365 يوماً)',
      description: 'قراءة يومية متوازنة تجمع بين العهد القديم والعهد الجديد لختم الكتاب المقدس كاملاً في سنة',
      totalDays: 365,
      days: days,
    );
  }

  // =========================================================
  // 4. Old Testament Complete (180 Days - 929 Chapters)
  // =========================================================
  static ReadingPlan _buildOldTestament180Plan() {
    final allReadings = <PlanReading>[];
    for (final book in oldTestamentBooks) {
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 180);

    return ReadingPlan(
      id: 'ot_180_days',
      title: 'رحلة العهد القديم (180 يوماً)',
      description: 'رحلة روحية وتاريخية عبر جميع أسفار العهد القديم بالترتيب من التكوين إلى ملاخي',
      totalDays: 180,
      days: days,
    );
  }

  // =========================================================
  // 5. Pentateuch / Law (45 Days - 187 Chapters)
  // =========================================================
  static ReadingPlan _buildLaw45Plan() {
    final lawBooks = ['التكوين', 'الخروج', 'اللاويين', 'العدد', 'التثنية'];
    final allReadings = <PlanReading>[];
    for (final bookName in lawBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 45);

    return ReadingPlan(
      id: 'ot_law_45_days',
      title: 'أسفار الشريعة والتوراة (45 يوماً)',
      description: 'أسفار موسى الخمسة: البدايات، الخروج، الشريعة، ورحلة البرية (187 أصحاحاً)',
      totalDays: 45,
      days: days,
    );
  }

  // =========================================================
  // 6. Historical Books (60 Days - 249 Chapters)
  // =========================================================
  static ReadingPlan _buildHistory60Plan() {
    final historyBooks = [
      'يشوع',
      'القضاة',
      'راعوث',
      'صموئيل الأول',
      'صموئيل الثاني',
      'الملوك الأول',
      'الملوك الثاني',
      'أخبار الأيام الأول',
      'أخبار الأيام الثاني',
      'عزرا',
      'نحميا',
      'أستير',
    ];
    final allReadings = <PlanReading>[];
    for (final bookName in historyBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 60);

    return ReadingPlan(
      id: 'ot_history_60_days',
      title: 'الأسفار التاريخية (60 يوماً)',
      description: 'تاريخ شعب الله من يشوع والقضاة والملوك حتى العودة من السبي وإعادة بناء أورشليم (249 أصحاحاً)',
      totalDays: 60,
      days: days,
    );
  }

  // =========================================================
  // 7. Poetic & Wisdom Books (60 Days - 243 Chapters)
  // =========================================================
  static ReadingPlan _buildPoetry60Plan() {
    final poetryBooks = ['أيوب', 'المزامير', 'الأمثال', 'الجامعة', 'نشيد الأنشاد'];
    final allReadings = <PlanReading>[];
    for (final bookName in poetryBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 60);

    return ReadingPlan(
      id: 'ot_poetry_60_days',
      title: 'الأسفار الشعرية والحكمية (60 يوماً)',
      description: 'تأملات أيوب، صلوات المزامير، حكمة الأمثال والجامعة، ومحبة نشيد الأنشاد (243 أصحاحاً)',
      totalDays: 60,
      days: days,
    );
  }

  // =========================================================
  // 8. Major Prophets (45 Days - 183 Chapters)
  // =========================================================
  static ReadingPlan _buildMajorProphets45Plan() {
    final majorProphetBooks = [
      'إشعياء',
      'إرميا',
      'مراثي إرميا',
      'حزقيال',
      'دانيال',
    ];
    final allReadings = <PlanReading>[];
    for (final bookName in majorProphetBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 45);

    return ReadingPlan(
      id: 'ot_major_prophets_45_days',
      title: 'الأنبياء الكبار (45 يوماً)',
      description: 'نبوات الخلاص والرجاء العظمى: إشعياء، إرميا، المراثي، حزقيال، ودانيال (183 أصحاحاً)',
      totalDays: 45,
      days: days,
    );
  }

  // =========================================================
  // 9. Minor Prophets (20 Days - 67 Chapters)
  // =========================================================
  static ReadingPlan _buildMinorProphets20Plan() {
    final minorProphetBooks = [
      'هوشع',
      'يوئيل',
      'عاموس',
      'عوبديا',
      'يونان',
      'ميخا',
      'ناحوم',
      'حبقوق',
      'صفنيا',
      'حجي',
      'زكريا',
      'ملاخي',
    ];
    final allReadings = <PlanReading>[];
    for (final bookName in minorProphetBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 20);

    return ReadingPlan(
      id: 'ot_minor_prophets_20_days',
      title: 'الأنبياء الصغار (20 يوماً)',
      description: 'رسائل التوبة والتجديد عبر أسفار الأنبياء الاثني عشر من هوشع إلى ملاخي (67 أصحاحاً)',
      totalDays: 20,
      days: days,
    );
  }

  // =========================================================
  // 10. Psalms & Proverbs (40 Days - 181 Chapters)
  // =========================================================
  static ReadingPlan _buildPsalmsAndProverbs40Plan() {
    final targetBooks = ['المزامير', 'الأمثال'];
    final allReadings = <PlanReading>[];

    for (final bookName in targetBooks) {
      final book = oldTestamentBooks.firstWhere((b) => b.name == bookName);
      for (int ch = 1; ch <= book.chapters; ch++) {
        allReadings.add(PlanReading(book: book.name, chapter: ch));
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 40);

    return ReadingPlan(
      id: 'psalms_proverbs_40_days',
      title: 'المزامير والأمثال (40 يوماً)',
      description: 'صلوات يومية وحكمة إلهية تملأ قلبك بالسلام طوال 40 يوماً',
      totalDays: 40,
      days: days,
    );
  }

  // =========================================================
  // 11. Deuterocanonical Books (30 Days - 148 Chapters)
  // =========================================================
  static ReadingPlan _buildDeuterocanonical30Plan() {
    final allReadings = <PlanReading>[];
    for (final book in canonicalBooks) {
      if (book.chapterNumbers != null && book.chapterNumbers!.isNotEmpty) {
        for (final ch in book.chapterNumbers!) {
          allReadings.add(PlanReading(book: book.name, chapter: ch));
        }
      } else {
        for (int ch = 1; ch <= book.chapters; ch++) {
          allReadings.add(PlanReading(book: book.name, chapter: ch));
        }
      }
    }

    final days = _distributeReadingsIntoDays(allReadings, 30);

    return ReadingPlan(
      id: 'deuterocanonical_30_days',
      title: 'الأسفار القانونية الثانية (30 يوماً)',
      description: 'رحلة مباركة عبر الأسفار القانونية وتتمات دانيال وأستير وسيراخ والمكابيين (148 أصحاحاً)',
      totalDays: 30,
      days: days,
    );
  }

  // Helper to distribute items across target days evenly
  static List<PlanDay> _distributeReadingsIntoDays(
    List<PlanReading> allReadings,
    int totalDays,
  ) {
    final days = <PlanDay>[];
    final total = allReadings.length;
    int currentIndex = 0;

    for (int day = 1; day <= totalDays; day++) {
      // Calculate how many items this day should have
      final remainingDays = totalDays - day + 1;
      final remainingItems = total - currentIndex;
      final countForThisDay = (remainingItems / remainingDays).round();

      final dayReadings = allReadings.sublist(
        currentIndex,
        (currentIndex + countForThisDay).clamp(0, total),
      );
      currentIndex += dayReadings.length;

      days.add(
        PlanDay(
          dayNumber: day,
          readings: dayReadings,
        ),
      );
    }

    return days;
  }

  static int countChaptersForBooks(List<BibleBook> books) {
    int total = 0;
    for (final book in books) {
      total += book.availableChapters.length;
    }
    return total;
  }

  static List<PlanReading> buildReadingsForBooks(List<BibleBook> books) {
    final readings = <PlanReading>[];
    for (final book in books) {
      for (final ch in book.availableChapters) {
        readings.add(PlanReading(book: book.name, chapter: ch));
      }
    }
    return readings;
  }

  static ReadingPlan buildCustomPlan({
    required String title,
    required List<BibleBook> selectedBooks,
    required int totalDays,
  }) {
    final allReadings = buildReadingsForBooks(selectedBooks);
    final safeDays =
        allReadings.isEmpty ? 1 : totalDays.clamp(1, allReadings.length);
    final days = _distributeReadingsIntoDays(allReadings, safeDays);

    final trimmedTitle = title.trim();
    final planTitle = trimmedTitle.isNotEmpty
        ? trimmedTitle
        : (selectedBooks.length == 1
            ? 'خطة ${selectedBooks.first.name} ($safeDays يوماً)'
            : 'خطة مخصصة • ${selectedBooks.length} أسفار ($safeDays يوماً)');

    final avgPerDay = allReadings.isEmpty
        ? '0'
        : (allReadings.length / safeDays).toStringAsFixed(1);
    final booksPreview = selectedBooks.length <= 3
        ? selectedBooks.map((b) => b.name).join(' و')
        : '${selectedBooks.length} أسفار مختارة';

    return ReadingPlan(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: planTitle,
      description:
          '$booksPreview (${allReadings.length} أصحاحاً • ~$avgPerDay أصحاح يومياً)',
      totalDays: safeDays,
      days: days,
      isCustom: true,
    );
  }
}
