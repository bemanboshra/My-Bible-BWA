class DailyVerse {
  final String verse;
  final String reference;
  final String bookName;
  final int chapterNumber;
  final int verseNumber;

  const DailyVerse({
    required this.verse,
    required this.reference,
    required this.bookName,
    required this.chapterNumber,
    required this.verseNumber,
  });
}

class DailyVersesData {
  static DailyVerse getVerseForDate(DateTime date) {
    final dUtc = DateTime.utc(date.year, date.month, date.day);
    final startOfYearUtc = DateTime.utc(date.year, 1, 1);
    final dayOfYear = dUtc.difference(startOfYearUtc).inDays;
    final index = (dayOfYear + date.year * 7) % verses.length;
    return verses[index];
  }

  static DailyVerse getVerseForToday() {
    return getVerseForDate(DateTime.now());
  }

  /// Returns the verses for each day of the current month up to today.
  /// Index 0 is today's verse (front card), followed by yesterday, then earlier days.
  /// Automatically resets on day 1 of every new month!
  static List<Map<String, dynamic>> getCurrentMonthVersesSoFar() {
    final now = DateTime.now();
    final todayDay = now.day;
    final List<Map<String, dynamic>> list = [];

    for (int d = todayDay; d >= 1; d--) {
      final date = DateTime(now.year, now.month, d);
      final verse = getVerseForDate(date);
      final isToday = (d == todayDay);
      final isYesterday = (d == todayDay - 1);
      final String label = isToday
          ? 'آية اليوم 🕊️'
          : (isYesterday ? 'آية أمس' : 'يوم $d من الشهر');

      list.add({
        'verse': verse,
        'day': d,
        'label': label,
        'isToday': isToday,
      });
    }

    return list;
  }

  static const List<DailyVerse> verses = [
    DailyVerse(
      verse:
          'فَتِّشُوا ٱلْكُتُبَ لِأَنَّكُمْ تَظُنُّونَ أَنَّ لَكُمْ فِيهَا حَيَاةً أَبَدِيَّةً. وَهِيَ ٱلَّتِي تَشْهَدُ لِي.',
      reference: 'يوحنا 5 : 39',
      bookName: 'يوحنا',
      chapterNumber: 5,
      verseNumber: 39,
    ),
    DailyVerse(
      verse:
          'وَٱلْفَاهِمُونَ يَضِيئُونَ كَضِيَاءِ ٱلْجَلَدِ، وَٱلَّذِينَ رَدُّوا كَثِيرِينَ إِلَى ٱلْبِرِّ كَٱلْكَوَاكِبِ إِلَى أَبَدِ ٱلدُّهُورِ.',
      reference: 'دانيال 12 : 3',
      bookName: 'دانيال',
      chapterNumber: 12,
      verseNumber: 3,
    ),
    DailyVerse(
      verse:
          'ٱلرَّبُّ رَاعِيَّ فَلَا يُعْوِزُنِي شَيْءٌ.',
      reference: 'المزامير 23 : 1',
      bookName: 'المزامير',
      chapterNumber: 23,
      verseNumber: 1,
    ),
    DailyVerse(
      verse:
          'لَا تَخَفْ لِأَنِّي مَعَكَ. لَا تَتَلَفَّتْ لِأَنِّي إِلَهُكَ. قَدْ أَيَّدْتُكَ وَأَعَنْتُكَ وَعَضَدْتُكَ بِيَمِينِ بِرِّي.',
      reference: 'إشعياء 41 : 10',
      bookName: 'إشعياء',
      chapterNumber: 41,
      verseNumber: 10,
    ),
    DailyVerse(
      verse:
          'تَعَالَوْا إِلَيَّ يا جَمِيعَ ٱلْمُتْعَبِينَ وَٱلثَّقِيلِي ٱلْأَحْمَالِ، وَأَنَا أُرِيحُكُمْ.',
      reference: 'متى 11 : 28',
      bookName: 'متى',
      chapterNumber: 11,
      verseNumber: 28,
    ),
    DailyVerse(
      verse:
          'سِرَاجٌ لِرِجْلِي كَلَامُكَ وَنُورٌ لِسَبِيلِي.',
      reference: 'المزامير 119 : 105',
      bookName: 'المزامير',
      chapterNumber: 119,
      verseNumber: 105,
    ),
    DailyVerse(
      verse:
          'أَسْتَطِيعُ كُلَّ شَيْءٍ فِي ٱلْمَسِيحِ ٱلَّذِي يُقَوِّينِي.',
      reference: 'فيلبي 4 : 13',
      bookName: 'فيلبي',
      chapterNumber: 4,
      verseNumber: 13,
    ),
    DailyVerse(
      verse:
          'لِأَنَّهُ هَكَذَا أَحَبَّ ٱللهُ ٱلْعَالَمَ حَتَّى بَذَلَ ٱبْنَهُ ٱلْوَحِيدَ، لِكَيْ لَا يَهْلِكَ كُلُّ مَنْ يُؤْمِنُ بِهِ، بَلْ تَكُونُ لَهُ ٱلْحَيَاةُ ٱلْأَبَدِيَّةُ.',
      reference: 'يوحنا 3 : 16',
      bookName: 'يوحنا',
      chapterNumber: 3,
      verseNumber: 16,
    ),
    DailyVerse(
      verse:
          'تَوَكَّلْ عَلَى ٱلرَّبِّ بِكُلِّ قَلْبِكَ، وَعَلَى فَهْمِكَ لَا تَعْتَمِدْ. فِي كُلِّ طُرُقِكَ ٱعْرِفْهُ، وَهُوَ يُقَوِّمُ سُبُلَكَ.',
      reference: 'الأمثال 3 : 5 - 6',
      bookName: 'الأمثال',
      chapterNumber: 3,
      verseNumber: 5,
    ),
    DailyVerse(
      verse:
          'سَلَامًا أَتْرُكُ لَكُمْ. سَلَامِي أُعْطِيكُمْ. لَيْسَ كَمَا يُعْطِي ٱلْعَالَمُ أُعْطِيكُمْ أَنَا. لَا تَضْطَرِبْ قُلُوبُكُمْ وَلَا تَرْهَبْ.',
      reference: 'يوحنا 14 : 27',
      bookName: 'يوحنا',
      chapterNumber: 14,
      verseNumber: 27,
    ),
    DailyVerse(
      verse:
          'اَلرَّبُّ نُورِي وَخَلَاصِي، مِمَّنْ أَخَافُ؟ ٱلرَّبُّ حِصْنُ حَيَاتِي، مِمَّنْ أَرْتَعِبُ؟',
      reference: 'المزامير 27 : 1',
      bookName: 'المزامير',
      chapterNumber: 27,
      verseNumber: 1,
    ),
    DailyVerse(
      verse:
          'وَأَمَّا مُنْتَظِرُو ٱلرَّبِّ فَيُجَدِّدُونَ قُوَّةً. يَرْفَعُونَ أَجْنِحَةً كَٱلنُّسُورِ. يَرْكُضُونَ وَلَا يَتْعَبُونَ. يَمْشُونَ وَلَا يُعْيُونَ.',
      reference: 'إشعياء 40 : 31',
      bookName: 'إشعياء',
      chapterNumber: 40,
      verseNumber: 31,
    ),
    DailyVerse(
      verse:
          'وَنَحْنُ نَعْلَمُ أَنَّ كُلَّ ٱلْأَشْيَاءِ تَعْمَلُ مَعًا لِلْخَيْرِ لِلَّذِينَ يُحِبُّونَ ٱللهَ، ٱلَّذِينَ هُمْ مَدْعُوُّونَ حَسَبَ قَصْدِهِ.',
      reference: 'رومية 8 : 28',
      bookName: 'رومية',
      chapterNumber: 8,
      verseNumber: 28,
    ),
    DailyVerse(
      verse:
          'لَا تَهْتَمُّوا بِشَيْءٍ، بَلْ فِي كُلِّ شَيْءٍ بِٱلصَّلَاةِ وَٱلدُّعَاءِ مَعَ ٱلشُّكْرِ، لِتُعْلَمْ طِلْبَاتُكُمْ لَدَى ٱللهِ.',
      reference: 'فيلبي 4 : 6',
      bookName: 'فيلبي',
      chapterNumber: 4,
      verseNumber: 6,
    ),
    DailyVerse(
      verse:
          'ٱلرَّبُّ قَرِيبٌ لِكُلِّ ٱلَّذِينَ يَدْعُونَهُ، ٱلَّذِينَ يَدْعُونَهُ بِٱلْحَقِّ.',
      reference: 'المزامير 145 : 18',
      bookName: 'المزامير',
      chapterNumber: 145,
      verseNumber: 18,
    ),
    DailyVerse(
      verse:
          'لِأَنِّي عَرَفْتُ ٱلْأَفْكَارَ ٱلَّتِي أَنَا مُفْتَكِرٌ بِهَا عَنْكُمْ، يَقُولُ ٱلرَّبُّ، أَفْكَارَ سَلَامٍ لَا شَرٍّ، لِأُعْطِيَكُمْ آخِرَةً وَرَجَاءً.',
      reference: 'إرميا 29 : 11',
      bookName: 'إرميا',
      chapterNumber: 29,
      verseNumber: 11,
    ),
    DailyVerse(
      verse:
          'ٱللهُ لَنَا مَلْجَأٌ وَقُوَّةٌ. عَوْنًا فِي ٱلضِّيْقَاتِ وُجِدَ شَدِيدًا.',
      reference: 'المزامير 46 : 1',
      bookName: 'المزامير',
      chapterNumber: 46,
      verseNumber: 1,
    ),
    DailyVerse(
      verse:
          'ٱفْرَحُوا كُلَّ حِينٍ. صَلُّوا بِلَا ٱنْقِطَاعٍ. ٱشْكُرُوا فِي كُلِّ شَيْءٍ، لِأَنَّ هَذِهِ هِيَ مَشِيئَةُ ٱللهِ فِي ٱلْمَسِيحِ يَسُوعَ مِنْ جِهَتِكُمْ.',
      reference: 'تسالونيكي الأولى 5 : 16 - 18',
      bookName: 'تسالونيكي الأولى',
      chapterNumber: 5,
      verseNumber: 16,
    ),
    DailyVerse(
      verse:
          'ذُوقُوا وَٱنْظُرُوا مَا أَطْيَبَ ٱلرَّبَّ! طُوبَى لِلرَّجُلِ ٱلْمُتَوَكِّلِ عَلَيْهِ.',
      reference: 'المزامير 34 : 8',
      bookName: 'المزامير',
      chapterNumber: 34,
      verseNumber: 8,
    ),
    DailyVerse(
      verse:
          'مُلْقِينَ كُلَّ هَمِّكُمْ عَلَيْهِ، لِأَنَّهُ هُوَ يَعْتَنِي بِكُمْ.',
      reference: 'بطرس الأولى 5 : 7',
      bookName: 'بطرس الأولى',
      chapterNumber: 5,
      verseNumber: 7,
    ),
    DailyVerse(
      verse:
          'فَقَالَ لِي: «تَكْفِيكَ نِعْمَتِي، لِأَنَّ قُوَّتِي فِي ٱلضَّعْفِ تُكْمَلُ». فَبِكُلِّ سُرُورٍ أَفْتَخِرُ بِٱلْحَرِيِّ فِي ضَعَفَاتِي، لِكَيْ تَحِلَّ عَلَيَّ قُوَّةُ ٱلْمَسِيحِ.',
      reference: 'كورنثوس الثانية 12 : 9',
      bookName: 'كورنثوس الثانية',
      chapterNumber: 12,
      verseNumber: 9,
    ),
    DailyVerse(
      verse:
          'قَالَ لَهَا يَسُوعُ: «أَنَا هُوَ ٱلْقِيَامَةُ وَٱلْحَيَاةُ. مَنْ آمَنَ بِي وَلَوْ مَاتَ فَسَيَحْيَا».',
      reference: 'يوحنا 11 : 25',
      bookName: 'يوحنا',
      chapterNumber: 11,
      verseNumber: 25,
    ),
    DailyVerse(
      verse:
          'ٱلرَّبُّ يُقَاتِلُ عَنْكُمْ وَأَنْتُمْ تَصْمُتُونَ.',
      reference: 'الخروج 14 : 14',
      bookName: 'الخروج',
      chapterNumber: 14,
      verseNumber: 14,
    ),
    DailyVerse(
      verse:
          'اَلصَّدِيقُ يُحِبُّ فِي كُلِّ وَقْتٍ، أَمَّا ٱلْأَخُ فَلِلشِّدَّةِ يُولَدُ.',
      reference: 'الأمثال 17 : 17',
      bookName: 'الأمثال',
      chapterNumber: 17,
      verseNumber: 17,
    ),
    DailyVerse(
      verse:
          'ثُمَّ كَلَّمَهُمْ يَسُوعُ أَيْضًا قَائِلًا: «أَنَا هُوَ نُورُ ٱلْعَالَمِ. مَنْ يَتْبَعْنِي فَلَا يَمْشِي فِي ٱلظُّلْمَةِ بَلْ يَكُونُ لَهُ نُورُ ٱلْحَيَاةِ».',
      reference: 'يوحنا 8 : 12',
      bookName: 'يوحنا',
      chapterNumber: 8,
      verseNumber: 12,
    ),
    DailyVerse(
      verse:
          'لَا تَشْمَتِي بِي يَا عَدُوَّتِي، إِذَا سَقَطْتُ أَقُومُ. إِذَا جَلَسْتُ فِي ٱلظُّلْمَةِ فَٱلرَّبُّ نُورٌ لِي.',
      reference: 'ميخا 7 : 8',
      bookName: 'ميخا',
      chapterNumber: 7,
      verseNumber: 8,
    ),
    DailyVerse(
      verse:
          'لِكُلِّ شَيْءٍ زَمَانٌ، وَلِكُلِّ أَمْرٍ تَحْتَ ٱلسَّمَاوَاتِ وَقْتٌ.',
      reference: 'الجامعة 3 : 1',
      bookName: 'الجامعة',
      chapterNumber: 3,
      verseNumber: 1,
    ),
    DailyVerse(
      verse:
          'فَمَاذَا نَقُولُ لِهَذَا؟ إِنْ كَانَ ٱللهُ مَعَنَا، فَمَنْ عَلَيْنَا؟',
      reference: 'رومية 8 : 31',
      bookName: 'رومية',
      chapterNumber: 8,
      verseNumber: 31,
    ),
    DailyVerse(
      verse:
          'ٱلرَّبُّ يَحْفَظُكَ مِنْ كُلِّ شَرٍّ. يَحْفَظُ نَفْسَكَ. ٱلرَّبُّ يَحْفَظُ خُرُوجَكَ وَدُخُولَكَ مِنَ ٱلْآنَ وَإِلَى ٱلدَّهْرِ.',
      reference: 'المزامير 121 : 7 - 8',
      bookName: 'المزامير',
      chapterNumber: 121,
      verseNumber: 7,
    ),
    DailyVerse(
      verse:
          'وَعَلِّمُوهُمْ أَنْ يَحْفَظُوا جَمِيعَ مَا أَوْصَيْتُكُمْ بِهِ. وَهَا أَنَا مَعَكُمْ كُلَّ ٱلْأَيَّامِ إِلَى ٱنْقِضَاءِ ٱلدَّهْرِ. آمِينَ.',
      reference: 'متى 28 : 20',
      bookName: 'متى',
      chapterNumber: 28,
      verseNumber: 20,
    ),
    DailyVerse(
      verse:
          'فَقَالَ لَهُ يَسُوعُ: «إِنْ كُنْتَ تَسْتَطِيعُ أَنْ تُؤْمِنَ. كُلُّ شَيْءٍ مُسْتَطَاعٌ لِلْمُؤْمِنِ».',
      reference: 'مرقس 9 : 23',
      bookName: 'مرقس',
      chapterNumber: 9,
      verseNumber: 23,
    ),
  ];
}
