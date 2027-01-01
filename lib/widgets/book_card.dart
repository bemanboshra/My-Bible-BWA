import 'dart:ui';
import 'package:flutter/material.dart';

import '../models/bible_book.dart';
import '../services/app_data.dart';

String? getBookImage(String bookName) {
  switch (bookName) {
    // Old Testament
    case 'التكوين':
      return 'assets/images/التكوين.png';
    case 'الخروج':
      return 'assets/images/الخروج.png';
    case 'اللاويين':
      return 'assets/images/اللاويين.png';
    case 'العدد':
      return 'assets/images/العدد.png';
    case 'التثنية':
      return 'assets/images/التثنية.png';
    case 'يشوع':
      return 'assets/images/يشوع.png';
    case 'القضاة':
      return 'assets/images/القضاة.png';
    case 'راعوث':
      return 'assets/images/راعوث.png';
    case 'صموئيل الأول':
      return 'assets/images/صموئيل الأول.png';
    case 'صموئيل الثاني':
      return 'assets/images/صموئيل الثاني.png';
    case 'الملوك الأول':
      return 'assets/images/الملوك الأول.png';
    case 'الملوك الثاني':
      return 'assets/images/الملوك الثاني.png';
    case 'أخبار الأيام الأول':
      return 'assets/images/أخبار الأيام الأول.png';
    case 'أخبار الأيام الثاني':
      return 'assets/images/أخبار الأيام الثاني.png';
    case 'عزرا':
      return 'assets/images/عزرا.png';
    case 'نحميا':
      return 'assets/images/نحميا.png';
    case 'أستير':
      return 'assets/images/أستير.png';
    case 'أيوب':
      return 'assets/images/أيوب.png';
    case 'المزامير':
      return 'assets/images/المزامير.png';
    case 'الأمثال':
      return 'assets/images/الأمثال.png';
    case 'الجامعة':
      return 'assets/images/الجامعة.png';
    case 'نشيد الأنشاد':
      return 'assets/images/نشيد الأنشاد.png';
    case 'إشعياء':
      return 'assets/images/إشعياء.png';
    case 'إرميا':
      return 'assets/images/إرميا.png';
    case 'مراثي إرميا':
      return 'assets/images/مراثي إرميا.png';
    case 'حزقيال':
      return 'assets/images/حزقيال.png';
    case 'دانيال':
      return 'assets/images/دانيال.png';
    case 'هوشع':
      return 'assets/images/هوشع.png';
    case 'يوئيل':
      return 'assets/images/يوئيل.png';
    case 'عاموس':
      return 'assets/images/عاموس.png';
    case 'عوبديا':
      return 'assets/images/عوبديا.png';
    case 'يونان':
      return 'assets/images/يونان.png';
    case 'ميخا':
      return 'assets/images/ميخا.png';
    case 'ناحوم':
      return 'assets/images/ناحوم.png';
    case 'حبقوق':
      return 'assets/images/حبقوق.png';
    case 'صفنيا':
      return 'assets/images/صفنيا.png';
    case 'حجي':
      return 'assets/images/حجي.png';
    case 'زكريا':
      return 'assets/images/زكريا.png';
    case 'ملاخي':
      return 'assets/images/ملاخي.png';

    // Canonical Books
    case 'طوبيا':
      return 'assets/images/طوبيا.png';
    case 'يهوديت':
      return 'assets/images/يهوديت.png';
    case 'تتمة أستير':
      return 'assets/images/تتمة أستير.png';
    case 'الحكمة':
      return 'assets/images/الحكمة.png';
    case 'يشوع بن سيراخ':
      return 'assets/images/يشوع بن سيراخ.png';
    case 'باروخ':
      return 'assets/images/باروخ.png';
    case 'تتمة دانيال':
      return 'assets/images/تتمة دانيال.png';
    case 'المكابيين الأول':
      return 'assets/images/المكابيين الأول.png';
    case 'المكابيين الثاني':
      return 'assets/images/المكابيين الثاني.png';
    case 'المزمور 151':
      return 'assets/images/المزمور 151.png';

    // New Testament
    case 'متى':
      return 'assets/images/متى.png';
    case 'مرقس':
      return 'assets/images/مرقس.png';
    case 'لوقا':
      return 'assets/images/لوقا.png';
    case 'يوحنا':
      return 'assets/images/يوحنا.png';
    case 'أعمال الرسل':
      return 'assets/images/أعمال الرسل.png';
    case 'رومية':
      return 'assets/images/رومية.png';
    case 'كورنثوس الأولى':
      return 'assets/images/كورنثوس الأولى.png';
    case 'كورنثوس الثانية':
      return 'assets/images/كورنثوس الثانية.png';
    case 'غلاطية':
      return 'assets/images/غلاطية.png';
    case 'أفسس':
      return 'assets/images/أفسس.png';
    case 'فيلبي':
      return 'assets/images/فيلبي.png';
    case 'كولوسي':
      return 'assets/images/كولوسي.png';
    case 'تسالونيكي الأولى':
      return 'assets/images/تسالونيكي الأولى.png';
    case 'تسالونيكي الثانية':
      return 'assets/images/تسالونيكي الثانية.png';
    case 'تيموثاوس الأولى':
      return 'assets/images/تيموثاوس الأولى.png';
    case 'تيموثاوس الثانية':
      return 'assets/images/تيموثاوس الثانية.png';
    case 'تيطس':
      return 'assets/images/تيطس.png';
    case 'فليمون':
      return 'assets/images/فليمون.png';
    case 'عبرانيين':
      return 'assets/images/عبرانيين.png';
    case 'يعقوب':
      return 'assets/images/يعقوب.png';
    case 'بطرس الأولى':
      return 'assets/images/بطرس الأولى.png';
    case 'بطرس الثانية':
      return 'assets/images/بطرس الثانية.png';
    case 'يوحنا الأولى':
      return 'assets/images/يوحنا الأولى.png';
    case 'يوحنا الثانية':
      return 'assets/images/يوحنا الثانية.png';
    case 'يوحنا الثالثة':
      return 'assets/images/يوحنا الثالثة.png';
    case 'يهوذا':
      return 'assets/images/يهوذا.png';
    case 'رؤيا يوحنا اللاهوتي':
      return 'assets/images/رؤيا يوحنا اللاهوتي.png';

    default:
      return null;
  }
}

Widget buildBookCard({
  required BuildContext context,
  required BibleBook book,
  required Widget Function(BuildContext context, BibleBook book) onOpen,
  Color borderColor = const Color(0xFF764622),
  Color fallbackIconColor = const Color(0xFF764622),
  Color fallbackTitleColor = const Color(0xFF764622),
  Color fallbackCountColor = const Color(0xFF5E4128),
  IconData fallbackIcon = Icons.auto_stories,
}) {
  final completed = AppData.getBookCompletedCount(
    book.name,
  );

  final imagePath = getBookImage(book.name);
  final isCoptic = AppData.copticTheme;

  final cardBg = isCoptic
      ? const Color(0xD6140D07)
      : (AppData.darkMode
          ? const Color(0xFF252B30)
          : const Color(0xFFD7B47A));

  final cardBorder = isCoptic ? const Color(0x99E5B56A) : borderColor;

  Widget content = Container(
    decoration: BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: cardBorder,
        width: isCoptic ? 1.3 : 1.0,
      ),
      boxShadow: isCoptic
          ? const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ]
          : null,
    ),
    child: imagePath != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: isCoptic
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        imagePath,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        cacheWidth: 360,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.medium,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0x221E140C),
                              Color(0x77140D07),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Image.asset(
                    imagePath,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    cacheWidth: 360,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  ),
          )
        : Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      fallbackIcon,
                      size: 40,
                      color: isCoptic
                          ? const Color(0xFFE5B56A)
                          : fallbackIconColor,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isCoptic
                            ? const Color(0xFFFFF7E8)
                            : fallbackTitleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed / ${book.availableChapters.length}',
                      style: TextStyle(
                        color: isCoptic
                            ? const Color(0xFFDFBF84)
                            : fallbackCountColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );

  if (isCoptic && imagePath == null) {
    content = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: content,
      ),
    );
  }

  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => onOpen(context, book),
        ),
      );
    },
    child: content,
  );
}