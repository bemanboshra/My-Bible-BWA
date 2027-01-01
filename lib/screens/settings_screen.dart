import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/app_data.dart';
import '../services/notification_service.dart';
import '../widgets/coptic_glass.dart';
import 'donation_screen.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isFontMenuExpanded = false;

  final List<Map<String, String>> _bibleFonts = const [
    {
      'id': 'amiri',
      'name': 'خط النسخ (أميري)',
      'desc': 'خط عربي كلاسيكي مريح جداً للقراءة والتشكيل',
    },
    {
      'id': 'cairo',
      'name': 'خط القاهرة (Cairo)',
      'desc': 'خط حديث وأنيق وعالي الوضوح على الشاشات',
    },
    {
      'id': 'scheherazade',
      'name': 'خط شهرزاد (Scheherazade)',
      'desc': 'خط نَسخي تراثي رصين ومميز',
    },
    {
      'id': 'almarai',
      'name': 'خط المراعي (Almarai)',
      'desc': 'خط عصري مبسط ومريح للعين',
    },
    {
      'id': 'tajawal',
      'name': 'خط تجوال (Tajawal)',
      'desc': 'خط هندسي معاصر وواضح جداً',
    },
    {
      'id': 'noto_naskh',
      'name': 'خط نوتو نسخ (Noto Naskh)',
      'desc': 'خط نسخ عربي رسمي وقياسي من جوجل',
    },
    {
      'id': 'el_messiri',
      'name': 'خط المسيري (El Messiri)',
      'desc': 'خط فني رقيق بحواف انسيابية',
    },
    {
      'id': 'changa',
      'name': 'خط تشانجا (Changa)',
      'desc': 'خط عريض وجذاب يعطي قوة للكلمات',
    },
    {
      'id': 'aref_ruqaa',
      'name': 'خط عارف رقعة (Aref Ruqaa)',
      'desc': 'خط رقعة تاريخي أصيل وعالي الفخامة',
    },
    {
      'id': 'system',
      'name': 'الخط الافتراضي (System)',
      'desc': 'الخط القياسي المدمج في نظام الهاتف',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final accentColor = isCoptic
        ? CopticColors.goldAccent
        : const Color(0xFFE78132);
    final headerColor = isCoptic
        ? CopticColors.goldAccent
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622));

    return CopticBackground(
      child: Scaffold(
        backgroundColor: isCoptic ? Colors.transparent : null,
        appBar: AppBar(
          title: const Text('الإعدادات'),
          centerTitle: true,
          backgroundColor: isCoptic
              ? const Color(0x88140D07)
              : (isDark ? const Color(0xDD2C3338) : const Color(0xD9A78A62)),
          foregroundColor: isCoptic
              ? CopticColors.ivoryText
              : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622)),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            // 1. المظهر
            Text(
              'المظهر',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: accentColor,
                title: const Text(
                  'الوضع الليلي',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                value: AppData.darkMode,
                onChanged: (v) async {
                  await AppData.setDarkMode(v);
                  setState(() {});
                },
              ),
            ),
            const SizedBox(height: 8),
            _card(
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFFE5B56A),
                secondary: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isCoptic
                        ? const Color(0x33E5B56A)
                        : (isDark
                              ? Colors.white10
                              : Colors.brown.withValues(alpha: 0.1)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const LatinCrossIcon(
                    width: 14,
                    height: 20,
                    color: Color(0xFFE5B56A),
                  ),
                ),
                title: const Text(
                  'الهوية القبطية',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                value: AppData.copticTheme,
                onChanged: (v) async {
                  await AppData.setCopticTheme(v);
                  setState(() {});
                },
              ),
            ),

            const SizedBox(height: 12),

            // 2. إشعار آية اليوم
            Text(
              'إشعار آية اليوم 🕊️',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: accentColor,
                    secondary: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: const Text(
                      'تفعيل إشعار آية اليوم',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      'استقبل آية اليوم في موعد تختاره يومياً على موبايلك',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark
                            ? Colors.white60
                            : const Color(0xFF6E5E4E),
                      ),
                    ),
                    value: AppData.dailyVerseNotificationEnabled,
                    onChanged: (v) async {
                      await AppData.setDailyVerseNotificationEnabled(v);
                      if (v) {
                        await NotificationService.scheduleDailyVerse(
                          hour: AppData.dailyVerseNotificationHour,
                          minute: AppData.dailyVerseNotificationMinute,
                          requestExactPermissionIfMissing: true,
                        );
                      } else {
                        await NotificationService.cancelDailyVerse();
                      }
                      setState(() {});
                    },
                  ),
                  if (AppData.dailyVerseNotificationEnabled) ...[
                    const Divider(height: 18),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.access_time_filled_rounded,
                        color: accentColor,
                        size: 22,
                      ),
                      title: const Text(
                        'وقت إرسال الإشعار',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: const Text(
                        'اضغط هنا لتحديد الساعة والدقيقة المناسبة لك',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _formatTimeOfDay(
                            AppData.dailyVerseNotificationHour,
                            AppData.dailyVerseNotificationMinute,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                        ),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: AppData.dailyVerseNotificationHour,
                            minute: AppData.dailyVerseNotificationMinute,
                          ),
                          builder: (context, child) {
                            return Directionality(
                              textDirection: TextDirection.rtl,
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          await AppData.setDailyVerseNotificationTime(
                            picked.hour,
                            picked.minute,
                          );
                          await NotificationService.scheduleDailyVerse(
                            hour: picked.hour,
                            minute: picked.minute,
                            requestExactPermissionIfMissing: true,
                          );
                          setState(() {});
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'تم ضبط موعد إشعار آية اليوم على: ${_formatTimeOfDay(picked.hour, picked.minute)}',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: accentColor,
                        ),
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: const Text(
                          'إرسال إشعار تجريبي الآن',
                          style: TextStyle(fontSize: 12.5),
                        ),
                        onPressed: () async {
                          final msg =
                              await NotificationService.showTestNotification();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(msg),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    if (kIsWeb)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'ملاحظة الويب: الجدولة اليومية التلقائية في الخلفية تعمل على تطبيق Android، بينما يدعم المتصفح الإشعار الفوري التجريبي عند منح الإذن.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: isDark
                                ? Colors.white60
                                : const Color(0xFF6E5E4E),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 3. حجم خط التطبيق (واجهة التطبيق)
            Text(
              'حجم خط التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'حجم خط الواجهة والقوائم',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${(AppData.appFontSizeScale * 100).round()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text('A', style: TextStyle(fontSize: 13)),
                      Expanded(
                        child: Slider(
                          min: 0.85,
                          max: 1.25,
                          divisions: 8,
                          activeColor: accentColor,
                          value: AppData.appFontSizeScale,
                          onChanged: (v) async {
                            await AppData.setAppFontSizeScale(v);
                            setState(() {});
                          },
                        ),
                      ),
                      const Text(
                        'A',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'يكبّر ويصغّر نصوص وعناوين وكروت التطبيق مع الحفاظ على إعدادات القراءة المستقلة.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : const Color(0xFF6E5E4E),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // تفسير الكتاب المقدس
            Text(
              'تفسير الكتاب المقدس 📖',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المُفسّر الافتراضي عند فتح التفسير',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: headerColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'يمكنك التبديل بين المفسرين في أي وقت داخل التفسير بضغطة واحدة.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white60 : const Color(0xFF6E5E4E),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...[
                    {
                      'id': 'fikry',
                      'title': 'القمص أنطونيوس فكري',
                      'subtitle': 'شرح مبسّط وتأملات روحية وتغطية لكل الأسفار',
                    },
                    {
                      'id': 'tadros',
                      'title': 'القمص تادرس يعقوب ملطي',
                      'subtitle': 'تفسير آبائي وكنسي عميق وأقوال آباء الكنيسة',
                    },
                    {
                      'id': 'last',
                      'title': 'تذكّر آخر اختيار',
                      'subtitle': 'يفتح دائماً على آخر مفسر كنت تقرأ له',
                    },
                  ].map((opt) {
                    final id = opt['id']!;
                    final selected = AppData.preferredCommentator == id;
                    return InkWell(
                      onTap: () async {
                        await AppData.setPreferredCommentator(id);
                        setState(() {});
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? accentColor.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? accentColor
                                : (isDark ? Colors.white12 : Colors.black12),
                            width: selected ? 1.4 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: selected
                                  ? accentColor
                                  : (isDark ? Colors.white54 : Colors.black45),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt['title']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    opt['subtitle']!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.white60
                                          : const Color(0xFF6E5E4E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 3. نمط خط الكتاب المقدس
            Text(
              'خط الكتاب المقدس',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live preview of the Bible font
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isCoptic
                          ? const Color(0x99100804)
                          : (isDark
                                ? const Color(0xFF1E2328)
                                : const Color(0xFFFFFDF8)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCoptic
                            ? const Color(0x77E5B56A)
                            : (isDark
                                  ? const Color(0x33FFFFFF)
                                  : const Color(0x22000000)),
                      ),
                    ),
                    child: Text(
                      'فَتِّشُوا الْكُتُبَ لأَنَّكُمْ تَظُنُّونَ أَنَّ لَكُمْ فِيهَا حَيَاةً أَبَدِيَّةً',
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: AppData.getBibleTextStyle(
                        fontSize: 19,
                        height: 1.8,
                        color: isCoptic
                            ? CopticColors.ivoryText
                            : (isDark
                                  ? const Color(0xFFF1EDE5)
                                  : const Color(0xFF3E2723)),
                      ),
                    ),
                  ),
                  // 1. Current selected font summary button
                  Builder(
                    builder: (context) {
                      final selectedFont = _bibleFonts.firstWhere(
                        (f) => f['id'] == AppData.bibleFontFamily,
                        orElse: () => _bibleFonts.first,
                      );

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _isFontMenuExpanded = !_isFontMenuExpanded;
                          });
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isCoptic
                                ? (_isFontMenuExpanded
                                      ? const Color(0xE5180F08)
                                      : const Color(0xD6140D07))
                                : (isDark
                                      ? (_isFontMenuExpanded
                                            ? const Color(0xFF2C3338)
                                            : const Color(0xFF20252A))
                                      : (_isFontMenuExpanded
                                            ? const Color(0xFFF2E7D7)
                                            : const Color(0xFFFAF5ED))),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCoptic
                                  ? const Color(0x99E5B56A)
                                  : (_isFontMenuExpanded
                                        ? accentColor
                                        : (isDark
                                              ? const Color(0x33FFFFFF)
                                              : const Color(0x33764622))),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.font_download_rounded,
                                  color: accentColor,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'نوع الخط المختار',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isCoptic
                                            ? CopticColors.subGoldText
                                            : Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      selectedFont['name']!,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: isCoptic
                                            ? CopticColors.brightGold
                                            : (isDark
                                                  ? const Color(0xFFF1EDE5)
                                                  : const Color(0xFF764622)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedRotation(
                                turns: _isFontMenuExpanded ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeInOutCubic,
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: accentColor,
                                  size: 26,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // 2. Animated Expandable Menu containing all 10 fonts
                  AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOutCubic,
                    child: _isFontMenuExpanded
                        ? Container(
                            margin: const EdgeInsets.only(top: 10),
                            decoration: BoxDecoration(
                              color: isCoptic
                                  ? const Color(0xF2120A05)
                                  : (isDark
                                        ? const Color(0xFF1E2328)
                                        : const Color(0xFFFDFBF7)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isCoptic
                                    ? const Color(0x99E5B56A)
                                    : (isDark
                                          ? const Color(0x22FFFFFF)
                                          : const Color(0x22764622)),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                children: _bibleFonts.map((f) {
                                  final isSelected =
                                      AppData.bibleFontFamily == f['id'];
                                  return InkWell(
                                    onTap: () async {
                                      await AppData.setBibleFontFamily(
                                        f['id']!,
                                      );
                                      if (mounted) {
                                        setState(() {
                                          _isFontMenuExpanded = false;
                                        });
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? accentColor.withValues(
                                                alpha: isCoptic ? 0.22 : 0.12,
                                              )
                                            : Colors.transparent,
                                        border: Border(
                                          bottom: BorderSide(
                                            color: isCoptic
                                                ? const Color(0x1AE5B56A)
                                                : (isDark
                                                      ? const Color(0x14FFFFFF)
                                                      : const Color(
                                                          0x14000000,
                                                        )),
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isSelected
                                                ? Icons.check_circle_rounded
                                                : Icons.radio_button_unchecked,
                                            color: isSelected
                                                ? accentColor
                                                : (isCoptic
                                                      ? CopticColors.goldAccent
                                                            .withValues(
                                                              alpha: 0.4,
                                                            )
                                                      : Colors.grey.withValues(
                                                          alpha: 0.5,
                                                        )),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  f['name']!,
                                                  style: AppData.getSpecificBibleTextStyle(
                                                    f['id']!,
                                                    fontSize: 16,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.w600,
                                                    color: isSelected
                                                        ? (isCoptic
                                                              ? CopticColors
                                                                    .brightGold
                                                              : accentColor)
                                                        : (isCoptic
                                                              ? CopticColors
                                                                    .ivoryText
                                                              : (isDark
                                                                    ? const Color(
                                                                        0xFFF1EDE5,
                                                                      )
                                                                    : const Color(
                                                                        0xFF4A3427,
                                                                      ))),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  f['desc']!,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: isCoptic
                                                        ? CopticColors
                                                              .subGoldText
                                                        : (isDark
                                                              ? Colors.white60
                                                              : const Color(
                                                                  0xFF756250,
                                                                )),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isSelected)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: accentColor.withValues(
                                                  alpha: 0.15,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'مُفعّل',
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: accentColor,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. حول التطبيق والدعم
            Text(
              'حول التطبيق والدعم ✨',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            const SizedBox(height: 8),
            _card(
              Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.coffee_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: const Text(
                      'دعم استمرار التطبيق',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                    subtitle: const Text(
                      'المساهمة لدعم المطور وتغطية تكاليف الصيانة والتحديثات',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DonationScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.privacy_tip_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: const Text(
                      'سياسة الخصوصية',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                    subtitle: const Text(
                      'بياناتك آمنة ومحفوظة محلياً بالكامل 100%',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.share_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: const Text(
                      'مشاركة التطبيق',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                    subtitle: const Text(
                      'شارك بركة كلمة الله مع عائلتك وأصدقائك',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                    onTap: () {
                      SharePlus.instance.share(
                        ShareParams(
                          text:
                              'أرشّح لك تطبيق mybible لقراءة ودراسة كلمة الله وخطط القراءة والتأملات والتفاسير بدون إعلانات وبشكل مجاني تماماً 🕊️📖',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isCoptic ? CopticColors.goldAccent : accentColor)
                                  .withValues(alpha: 0.3),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ],
                      border: Border.all(
                        color: isCoptic ? CopticColors.goldAccent : accentColor,
                        width: 1.8,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        (isCoptic || isDark)
                            ? 'assets/images/dev_logo_dark.jpg'
                            : 'assets/images/dev_logo_light.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Text(
                    'تطبيق mybible',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isCoptic
                          ? CopticColors.subGoldText
                          : (isDark ? Colors.white54 : const Color(0xFF8D7B68)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الإصدار 1.0.0 • صُنع بكل محبة 🕊️',
                    style: TextStyle(
                      fontSize: 11,
                      color: isCoptic
                          ? CopticColors.subGoldText.withValues(alpha: 0.7)
                          : (isDark ? Colors.white38 : const Color(0xFFA89F91)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _formatTimeOfDay(int hour, int minute) {
    final period = hour >= 12 ? 'م' : 'ص';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  Widget _card(Widget child) {
    if (AppData.copticTheme) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x551E140C),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x77E5B56A), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppData.darkMode
            ? const Color(0xFF252B30)
            : const Color(0xE8F8F0E3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppData.darkMode
              ? const Color(0x445D8B87)
              : const Color(0x668B6A3E),
        ),
      ),
      child: child,
    );
  }
}
