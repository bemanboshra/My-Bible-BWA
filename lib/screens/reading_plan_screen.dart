import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/reading_plans_data.dart';
import '../models/reading_plan.dart';
import '../services/app_data.dart';
import '../services/reading_plan_service.dart';
import '../widgets/coptic_glass.dart';
import '../widgets/create_reading_plan_sheet.dart';
import 'reading_screen.dart';

class ReadingPlanScreen extends StatefulWidget {
  const ReadingPlanScreen({super.key});

  @override
  State<ReadingPlanScreen> createState() => _ReadingPlanScreenState();
}

class _ReadingPlanScreenState extends State<ReadingPlanScreen> {
  late ReadingPlan _currentPlan;
  late PageController _pageController;
  late ValueNotifier<int> _pageNotifier;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentPlan = ReadingPlanService.getActivePlan();
    final allPlans = ReadingPlanService.getAllPlans();
    final initialIdx = allPlans.indexWhere((p) => p.id == _currentPlan.id);
    _pageIndex = initialIdx != -1 ? initialIdx : 0;
    _currentPlan = allPlans[_pageIndex];
    _pageController = PageController(initialPage: _pageIndex);
    _pageNotifier = ValueNotifier<int>(_pageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageNotifier.dispose();
    super.dispose();
  }

  void _shareProgressForPlan(ReadingPlan plan) {
    final completedDays = ReadingPlanService.getCompletedDaysCount(plan);
    final progress = (ReadingPlanService.getProgressFraction(plan) * 100)
        .toInt();

    final message =
        '''
📖 بتابع قراءة الكتاب المقدس عبر "${plan.title}"
🎯 أنجزت حتى الآن $completedDays يوماً بنسبة $progress%
حمّل تطبيق My Bible وشاركني لنقرأ معاً ✝️🕊️
''';

    Share.share(message);
  }

  Future<void> _openCreatePlanSheet() async {
    final request = await showModalBottomSheet<CustomPlanRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreateReadingPlanSheet(),
    );

    if (request == null || !mounted) return;
    await _prepareAndSaveCustomPlan(request);
  }

  Future<void> _prepareAndSaveCustomPlan(CustomPlanRequest request) async {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final dialogBg = isCoptic
        ? const Color(0xFA140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final accentColor = isCoptic
        ? CopticColors.brightGold
        : const Color(0xFFE78132);
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final totalChapters = ReadingPlansData.countChaptersForBooks(
      request.selectedBooks,
    );

    BuildContext? dialogCtx;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        dialogCtx = ctx;
        return PopScope(
          canPop: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              backgroundColor: dialogBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: borderColor),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'جاري إعداد الخطة...',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'حساب وتقسيم $totalChapters أصحاحاً على ${request.totalDays} يوماً',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: textColor.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(seconds: 3),
                      builder: (context, value, _) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                            backgroundColor: isDark || isCoptic
                                ? const Color(0x33FFFFFF)
                                : const Color(0x228B6A3E),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              accentColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    late ReadingPlan newPlan;
    try {
      newPlan = ReadingPlansData.buildCustomPlan(
        title: request.title,
        selectedBooks: request.selectedBooks,
        totalDays: request.totalDays,
      );
      await Future.wait([
        Future<void>.delayed(const Duration(seconds: 3)),
        ReadingPlanService.addCustomPlan(newPlan),
      ]);
    } finally {
      if (dialogCtx != null && dialogCtx!.mounted) {
        Navigator.pop(dialogCtx!);
      }
    }

    if (!mounted) return;

    setState(() {
      _pageIndex = 0;
      _currentPlan = newPlan;
      _pageNotifier.value = 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إعداد "${newPlan.title}" بنجاح'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDeleteCustomPlan(ReadingPlan plan) async {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final dialogBg = isCoptic
        ? const Color(0xFA140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: borderColor),
          ),
          title: Text(
            'حذف الخطة المخصصة',
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          content: Text(
            'هل تريد حذف "${plan.title}"؟ لن يتأثر سجل الأصحاحات التي أتممت قراءتها.',
            style: TextStyle(color: textColor.withValues(alpha: 0.85)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('إلغاء', style: TextStyle(color: textColor)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'حذف',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    await ReadingPlanService.deleteCustomPlan(plan.id);
    if (!mounted) return;

    final allPlans = ReadingPlanService.getAllPlans();
    final nextIndex = _pageIndex.clamp(0, allPlans.length - 1);
    setState(() {
      _pageIndex = nextIndex;
      _currentPlan = allPlans[nextIndex];
      _pageNotifier.value = nextIndex;
    });
    await ReadingPlanService.setActivePlan(_currentPlan.id);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(nextIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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

    final allPlans = ReadingPlanService.getAllPlans();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: const Text('خطط القراءة'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x88140D07)
                : (isDark
                      ? const Color(0xDD2C3338)
                      : const Color.fromARGB(255, 150, 124, 88)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                      ? const Color(0xFFF1EDE5)
                      : const Color.fromARGB(255, 76, 52, 37)),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_rounded, size: 28),
                tooltip: 'تشكيل خطة قراءة جديدة',
                onPressed: _openCreatePlanSheet,
              ),
            ],
          ),
          body: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // 1. Top Section (Carousel + Dots + Instructions + Section Title)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Column(
                    children: [
                      // Carousel
                      SizedBox(
                        height: 275,
                        child: PageView.builder(
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(),
                          itemCount: allPlans.length,
                          onPageChanged: (index) async {
                            if (index < 0 || index >= allPlans.length) return;
                            _pageIndex = index;
                            _currentPlan = allPlans[index];
                            _pageNotifier.value = index;
                            await ReadingPlanService.setActivePlan(
                              _currentPlan.id,
                            );
                          },
                          itemBuilder: (context, index) {
                            final plan = allPlans[index];
                            final completedDays =
                                ReadingPlanService.getCompletedDaysCount(plan);
                            final remainingDays =
                                plan.totalDays - completedDays;
                            final progressFraction =
                                ReadingPlanService.getProgressFraction(plan);
                            final progressPercent = (progressFraction * 100)
                                .toInt();

                            final cardWidget = Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: borderColor,
                                  width: isCoptic ? 1.2 : 1.0,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: accentColor.withValues(
                                            alpha: 0.15,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          plan.isCustom
                                              ? Icons.auto_stories_rounded
                                              : Icons.emoji_events_rounded,
                                          color: accentColor,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    plan.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: textColor,
                                                    ),
                                                  ),
                                                ),
                                                if (plan.isCustom) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 7,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: accentColor
                                                          .withValues(
                                                            alpha: 0.16,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      border: Border.all(
                                                        color: accentColor
                                                            .withValues(
                                                              alpha: 0.45,
                                                            ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'مخصصة',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: isCoptic
                                                            ? CopticColors
                                                                  .brightGold
                                                            : accentColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              plan.description,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: textColor.withValues(
                                                  alpha: 0.75,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (plan.isCustom)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 20,
                                          ),
                                          color: isDark || isCoptic
                                              ? const Color(0xFFFF8A80)
                                              : const Color(0xFFC62828),
                                          tooltip: 'حذف الخطة المخصصة',
                                          constraints: const BoxConstraints(
                                            minWidth: 34,
                                            minHeight: 34,
                                          ),
                                          padding: EdgeInsets.zero,
                                          onPressed: () =>
                                              _confirmDeleteCustomPlan(plan),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: progressFraction,
                                      minHeight: 8,
                                      backgroundColor: isDark
                                          ? const Color(0x33FFFFFF)
                                          : const Color(0x228B6A3E),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        accentColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _statItem(
                                          'الأيام المنجزة',
                                          '$completedDays',
                                          isDark,
                                        ),
                                      ),
                                      Expanded(
                                        child: _statItem(
                                          'المتبقية',
                                          '$remainingDays',
                                          isDark,
                                        ),
                                      ),
                                      Expanded(
                                        child: _statItem(
                                          'نسبة الإنجاز',
                                          '$progressPercent%',
                                          isDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isCoptic
                                            ? const Color(0x99784E12)
                                            : const Color(0xCC6D4C41),
                                        foregroundColor: isCoptic
                                            ? CopticColors.ivoryText
                                            : const Color(0xFFFFF0D0),
                                        side: isCoptic
                                            ? const BorderSide(
                                                color: Color(0x99E5B56A),
                                              )
                                            : null,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.share_rounded,
                                        size: 18,
                                      ),
                                      label: const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'شارك تقدمك وشجّع أصحابك',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _shareProgressForPlan(plan),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            return cardWidget;
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Dot Indicators with ValueListenableBuilder (Smooth & Instant)
                      ValueListenableBuilder<int>(
                        valueListenable: _pageNotifier,
                        builder: (context, activeIndex, _) {
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(allPlans.length, (index) {
                                final isSelected = activeIndex == index;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: isSelected ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? accentColor
                                        : (isDark
                                              ? Colors.white.withValues(
                                                  alpha: 0.25,
                                                )
                                              : const Color(0x448B6A3E)),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                );
                              }),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 6),

                      // Swipe hint
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.swipe_rounded,
                              size: 14,
                              color: isDark
                                  ? Colors.white38
                                  : const Color(0x998B6A3E),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'اسحب الكارت للتنقل بين الـ ${allPlans.length} خطط',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white38
                                      : const Color(0x998B6A3E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Section Title
                      ValueListenableBuilder<int>(
                        valueListenable: _pageNotifier,
                        builder: (context, activeIndex, _) {
                          final plan =
                              allPlans[activeIndex.clamp(
                                0,
                                allPlans.length - 1,
                              )];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_month_rounded,
                                  color: accentColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'جدول أيام ${plan.title} (${plan.totalDays} يوماً):',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Days List (Lazy & Virtualized via SliverList for instant 60/120 FPS performance)
              ValueListenableBuilder<int>(
                valueListenable: _pageNotifier,
                builder: (context, activeIndex, _) {
                  final plan =
                      allPlans[activeIndex.clamp(0, allPlans.length - 1)];
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, dayIndex) {
                        final day = plan.days[dayIndex];
                        final isDone = ReadingPlanService.isDayCompleted(
                          plan,
                          day,
                        );

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDone
                                  ? Colors.green.withValues(alpha: 0.5)
                                  : borderColor,
                            ),
                          ),
                          child: ExpansionTile(
                            leading: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              child: Icon(
                                isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isDone
                                    ? Colors.green
                                    : (isCoptic
                                          ? CopticColors.goldAccent.withValues(
                                              alpha: 0.5,
                                            )
                                          : (isDark
                                                ? Colors.white38
                                                : const Color(0xFF8B6A3E))),
                                size: 24,
                              ),
                            ),
                            title: Text(
                              'اليوم ${day.dayNumber}: ${day.summary}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            children: day.readings.map((r) {
                              final readDone =
                                  ReadingPlanService.isReadingCompleted(r);
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                leading: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4.0,
                                  ),
                                  child: Icon(
                                    readDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: readDone
                                        ? Colors.green
                                        : (isCoptic
                                              ? CopticColors.goldAccent
                                                    .withValues(alpha: 0.4)
                                              : (isDark
                                                    ? Colors.white38
                                                    : const Color(0xFF8B6A3E))),
                                    size: 20,
                                  ),
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReadingScreen(
                                        bookName: r.book,
                                        chapterNumber: r.chapter,
                                      ),
                                    ),
                                  );
                                  setState(() {});
                                },
                                title: Text(
                                  '${r.book} - الأصحاح ${r.chapter}',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: readDone
                                        ? FontWeight.normal
                                        : FontWeight.w600,
                                    decoration: readDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                trailing: TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: isCoptic
                                        ? CopticColors.brightGold
                                        : null,
                                  ),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ReadingScreen(
                                          bookName: r.book,
                                          chapterNumber: r.chapter,
                                        ),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                  child: const Text('اقرأ الآن'),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }, childCount: plan.days.length),
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String title, String value, bool isDark) {
    final isCoptic = AppData.copticTheme;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isCoptic
                ? CopticColors.brightGold
                : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427)),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: isCoptic
                ? CopticColors.subGoldText
                : (isDark ? Colors.white60 : Colors.brown.shade400),
          ),
        ),
      ],
    );
  }
}
