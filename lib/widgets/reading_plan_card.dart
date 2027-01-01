import 'package:flutter/material.dart';

import '../models/reading_plan.dart';
import '../screens/reading_plan_screen.dart';
import '../screens/reading_screen.dart';
import '../services/app_data.dart';
import '../services/reading_plan_service.dart';
import 'coptic_glass.dart';

class ReadingPlanCard extends StatelessWidget {
  final VoidCallback onPlanUpdated;

  const ReadingPlanCard({super.key, required this.onPlanUpdated});

  @override
  Widget build(BuildContext context) {
    final plan = ReadingPlanService.getActivePlan();
    final currentDay = ReadingPlanService.getCurrentDay(plan);
    final progressFraction = ReadingPlanService.getProgressFraction(plan);
    final progressPercent = (progressFraction * 100).toInt();
    final isDayDone = ReadingPlanService.isDayCompleted(plan, currentDay);

    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark
              ? const Color.fromARGB(68, 122, 250, 239)
              : const Color(0x668B6A3E));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final accentColor = isCoptic
        ? CopticColors.goldAccent
        : const Color(0xFFE78132);

    final cardContent = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: isCoptic ? 1.2 : 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Plan Title & Details Button
          InkWell(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReadingPlanScreen()),
              );
              onPlanUpdated();
            },
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.flag_rounded, color: accentColor, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'اليوم ${currentDay.dayNumber} من ${plan.totalDays} • تم إنجاز $progressPercent%',
                          style: TextStyle(
                            fontSize: 12,
                            color: textColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: textColor.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressFraction,
              minHeight: 7,
              backgroundColor: isDark
                  ? const Color(0x33FFFFFF)
                  : const Color(0x228B6A3E),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),

          const SizedBox(height: 12),

          // Today's Readings Tag
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCoptic
                  ? const Color(0x95100804)
                  : (isDark
                        ? const Color(0x33000000)
                        : const Color(0x228B6A3E)),
              borderRadius: BorderRadius.circular(12),
              border: isCoptic
                  ? Border.all(color: const Color(0x66E5B56A))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  isDayDone ? Icons.check_circle : Icons.menu_book_rounded,
                  size: 16,
                  color: isDayDone
                      ? Colors.green
                      : (isCoptic ? CopticColors.goldAccent : accentColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isDayDone
                        ? 'أحسنت! أتممت قراءات اليوم: ${currentDay.summary}'
                        : 'المطلوب اليوم: ${currentDay.summary}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Main Action Button requested by user:
          // «قراءات اليوم حسب الخطة ▶️»
          GestureDetector(
            onTap: () => _openTodayReadings(context, currentDay),
            child: Container(
              height: 48,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isCoptic ? null : const Color(0xCC6D4C41),
                gradient: isCoptic
                    ? const LinearGradient(
                        colors: [Color(0x889E6B20), Color(0x88784E12)],
                      )
                    : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCoptic
                      ? const Color(0x99E5B56A)
                      : const Color(0x66FFF0D0),
                  width: isCoptic ? 1.2 : 1.0,
                ),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    offset: Offset(0, 3),
                    color: Color(0x1A000000),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'قراءات اليوم حسب الخطة',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isCoptic
                              ? CopticColors.ivoryText
                              : const Color(0xFFFFF0D0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.play_arrow_rounded,
                        color: isCoptic
                            ? CopticColors.goldAccent
                            : const Color(0xFFFFF0D0),
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return cardContent;
  }

  void _openTodayReadings(BuildContext context, PlanDay day) {
    if (day.readings.isEmpty) return;

    if (day.readings.length == 1) {
      final r = day.readings.first;
      _navigateToReading(context, r.book, r.chapter);
      return;
    }

    // If multiple readings, show bottom sheet with checklist
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isCoptic = AppData.copticTheme;
            final isDark = AppData.darkMode;
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isCoptic
                      ? const Color(0xFA140D07)
                      : (isDark
                            ? const Color(0xFF252B30)
                            : const Color(0xFFFFF8EA)),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(
                    color: isCoptic
                        ? const Color(0x99E5B56A)
                        : (isDark
                              ? const Color(0x445D8B87)
                              : const Color(0x668B6A3E)),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.checklist_rtl_rounded,
                            color: isCoptic
                                ? CopticColors.brightGold
                                : const Color(0xFFE78132),
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'قراءات اليوم ${day.dayNumber}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: isCoptic
                                  ? CopticColors.ivoryText
                                  : (isDark
                                        ? const Color(0xFFF1EDE5)
                                        : const Color(0xFF4A3427)),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: isCoptic ? CopticColors.ivoryText : null,
                            ),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...day.readings.map((r) {
                        final completed = ReadingPlanService.isReadingCompleted(
                          r,
                        );
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isCoptic
                                ? const Color(0xD6140D07)
                                : (isDark
                                      ? const Color(0x22FFFFFF)
                                      : const Color(0x228B6A3E)),
                            borderRadius: BorderRadius.circular(14),
                            border: isCoptic
                                ? Border.all(color: const Color(0x66E5B56A))
                                : null,
                          ),
                          child: ListTile(
                            leading: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              child: Icon(
                                completed
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: completed
                                    ? Colors.green
                                    : (isCoptic
                                          ? CopticColors.goldAccent.withValues(
                                              alpha: 0.5,
                                            )
                                          : const Color(0xFF8B6A3E)),
                                size: 22,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              _navigateToReading(context, r.book, r.chapter);
                            },
                            title: Text(
                              '${r.book} - الأصحاح ${r.chapter}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isCoptic
                                    ? CopticColors.ivoryText
                                    : (isDark
                                          ? const Color(0xFFF1EDE5)
                                          : const Color(0xFF4A3427)),
                                decoration: completed
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isCoptic
                                    ? const Color(0x99784E12)
                                    : const Color(0xCC6D4C41),
                                foregroundColor: isCoptic
                                    ? CopticColors.ivoryText
                                    : const Color(0xFFFFF0D0),
                                side: isCoptic
                                    ? const BorderSide(color: Color(0x99E5B56A))
                                    : null,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _navigateToReading(context, r.book, r.chapter);
                              },
                              child: const Text('قراءة'),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _navigateToReading(
    BuildContext context,
    String book,
    int chapter,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingScreen(bookName: book, chapterNumber: chapter),
      ),
    );
    onPlanUpdated();
  }
}
