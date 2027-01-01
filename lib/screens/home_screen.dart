import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../data/daily_verses_data.dart';
import '../services/app_data.dart';
import '../services/reading_plan_service.dart';
import '../services/book_image_precache.dart';
import '../services/notification_service.dart';
import '../widgets/coptic_glass.dart';
import '../widgets/add_to_pharmacy_sheet.dart';
import '../widgets/home_widgets.dart';
import '../widgets/reading_plan_card.dart';
import '../widgets/verse_commentary_sheet.dart';
import 'bible_pharmacy_screen.dart';
import 'canonical_books_screen.dart';
import 'commentary_screen.dart';
import 'edit_meditation_screen.dart';
import 'favorites_screen.dart';
import 'history_screen.dart';
import 'meditations_screen.dart';
import 'new_testament_screen.dart';
import 'old_testament_screen.dart';
import 'progress_screen.dart';
import 'reading_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'verse_image_maker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static final ValueNotifier<int> navigateToHomeVerseTrigger =
      ValueNotifier<int>(0);

  static void resetToHomeVerse() {
    navigateToHomeVerseTrigger.value++;
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  PageController? _versePageController;
  int _versePageIndex = 0;
  List<Map<String, dynamic>>? _cachedMonthVerses;

  List<Map<String, dynamic>> _getMonthVerses() {
    if (_cachedMonthVerses != null) return _cachedMonthVerses!;
    _cachedMonthVerses = DailyVersesData.getCurrentMonthVersesSoFar();
    return _cachedMonthVerses!;
  }

  @override
  void initState() {
    super.initState();
    HomeScreen.navigateToHomeVerseTrigger.addListener(
      _onTriggerNavigateToHomeVerse,
    );
    if (NotificationService.pendingNavigateToHomeVerse) {
      NotificationService.pendingNavigateToHomeVerse = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onTriggerNavigateToHomeVerse();
      });
    }
  }

  void _onTriggerNavigateToHomeVerse() {
    if (!mounted) return;
    setState(() {
      _selectedIndex = 0;
      _versePageIndex = 0;
    });
    if (_versePageController != null && _versePageController!.hasClients) {
      _versePageController!.jumpToPage(0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) {
            BookImagePrecache.precacheAll(context);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    HomeScreen.navigateToHomeVerseTrigger.removeListener(
      _onTriggerNavigateToHomeVerse,
    );
    _versePageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final pages = [_homeBody(), _homeBody(), const SettingsScreen()];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: _selectedIndex == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _selectedIndex != 0) {
            setState(() => _selectedIndex = 0);
          }
        },
        child: CopticBackground(
          isHomeScreen: true,
          child: Scaffold(
            backgroundColor: isCoptic ? Colors.transparent : null,
            body: IndexedStack(
              index: _selectedIndex == 1 ? 0 : _selectedIndex,
              children: pages,
            ),
            bottomNavigationBar: _buildBottomBar(),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final accentColor = isCoptic
        ? CopticColors.goldAccent
        : const Color(0xFFE78132);
    final bgColor = isCoptic
        ? const Color(0xEA120A05)
        : (isDark ? const Color(0xDD20242A) : const Color(0xE8FFF8EA));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));
    final unselectedColor = isCoptic
        ? CopticColors.subGoldText.withValues(alpha: 0.6)
        : (isDark ? Colors.white60 : const Color(0xFF756250));

    final items = const [
      {
        'icon': Icons.home_outlined,
        'selectedIcon': Icons.home,
        'label': 'الرئيسية',
      },
      {
        'icon': Icons.play_circle_outline_rounded,
        'selectedIcon': Icons.play_circle_fill_rounded,
        'label': 'متابعة',
      },
      {
        'icon': Icons.settings_outlined,
        'selectedIcon': Icons.settings,
        'label': 'الإعدادات',
      },
    ];

    Widget barContent = Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            offset: const Offset(0, 5),
            color: isCoptic
                ? const Color(0x60000000)
                : Colors.black.withValues(alpha: 0.16),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (index) {
          final isSelected = _selectedIndex == index;
          final item = items[index];
          return Expanded(
            child: InkWell(
              onTap: () {
                if (index == 1) {
                  _continueReading(context);
                } else {
                  setState(() => _selectedIndex = index);
                }
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accentColor.withValues(
                          alpha: isCoptic ? 0.25 : (isDark ? 0.20 : 0.14),
                        )
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected
                          ? (item['selectedIcon'] as IconData)
                          : (item['icon'] as IconData),
                      color: isSelected ? accentColor : unselectedColor,
                      size: 22,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected ? accentColor : unselectedColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );

    if (isCoptic) {
      barContent = ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: barContent,
        ),
      );
    }

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: barContent,
    );
  }

  Widget _homeBody() {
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

    return Scaffold(
      backgroundColor: isCoptic ? Colors.transparent : null,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            floating: false,
            snap: false,
            pinned: false,
            toolbarHeight: isCoptic ? 65 : kToolbarHeight,
            title: isCoptic
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const GoldenCrossDivider(
                        crossWidth: 14,
                        crossHeight: 22,
                        lineWidth: 46,
                        color: Color(0xFFE5B56A),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'My Bible',
                        style: GoogleFonts.cinzel(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFFF7E8),
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  )
                : const Text('My Bible 🕊️'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? Colors.transparent
                : (isDark ? const Color(0xDD2C3338) : const Color(0xD9A78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF764622)),
            elevation: 0,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Dynamic Daily Verse of the Day Card
                  _buildDailyVerseCard(
                    cardBg,
                    borderColor,
                    textColor,
                    accentColor,
                    isDark,
                  ),
                  const SizedBox(height: 16),

                  // Small Action Shortcuts
                  Row(
                    children: [
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'السجل',
                          Icons.history,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HistoryScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'النسبة',
                          Icons.pie_chart,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProgressScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'البحث',
                          Icons.search,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SearchScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'المفضلة',
                          Icons.favorite_rounded,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const FavoritesScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'التأملات',
                          Icons.auto_stories,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MeditationsScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'صانع الصور',
                          Icons.image_outlined,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const VerseImageMakerScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'صيدلية الآيات',
                          null,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BiblePharmacyScreen(),
                              ),
                            );
                            setState(() {});
                          },
                          customIcon: const VectorCrossIcon(
                            size: 21,
                            color: Color(0xFFFFF0D0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HomeWidgets.smallButton(
                          'تفسير الكتاب',
                          Icons.menu_book_rounded,
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CommentaryScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ReadingPlanCard(onPlanUpdated: () => setState(() {})),
                  const SizedBox(height: 18),
                  HomeWidgets.testamentCard(
                    'assets/images/old_testament.png',
                    () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OldTestamentScreen(),
                        ),
                      );
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 14),
                  HomeWidgets.testamentCard(
                    'assets/images/new_testament.png',
                    () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NewTestamentScreen(),
                        ),
                      );
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 14),
                  HomeWidgets.testamentCard(
                    'assets/images/canonical_books.png',
                    () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CanonicalBooksScreen(),
                        ),
                      );
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyVerseCard(
    Color cardBg,
    Color borderColor,
    Color textColor,
    Color accentColor,
    bool isDark,
  ) {
    final isCoptic = AppData.copticTheme;
    final monthItems = _getMonthVerses();
    _versePageController ??= PageController(initialPage: 0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 255,
          child: PageView.builder(
            controller: _versePageController,
            physics: const BouncingScrollPhysics(),
            itemCount: monthItems.length,
            onPageChanged: (idx) {
              setState(() => _versePageIndex = idx);
            },
            itemBuilder: (context, index) {
              final item = monthItems[index];
              final verse = item['verse'] as DailyVerse;
              final isToday = item['isToday'] as bool;
              final label = item['label'] as String;
              final isFav = AppData.isFavorite(
                verse.bookName,
                verse.chapterNumber,
                verse.verseNumber,
              );

              final cardChild = Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 2),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Header Badge
                    Row(
                      mainAxisAlignment: isCoptic
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
                        if (isCoptic) const SizedBox(width: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isCoptic
                                ? const Color(0x33E5B56A)
                                : accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: isCoptic
                                ? Border.all(color: const Color(0x44E5B56A))
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isToday
                                    ? Icons.auto_awesome
                                    : Icons.history_edu_rounded,
                                size: 13,
                                color: accentColor,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isCoptic)
                          const Text(
                            '”',
                            style: TextStyle(
                              color: CopticColors.goldAccent,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              height: 0.8,
                            ),
                          ),
                      ],
                    ),

                    // Verse Text & Reference (Scrollable in case of long verses)
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                '« ${verse.verse} »',
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.noScaling,
                                style: AppData.getBibleTextStyle(
                                  fontSize: isCoptic ? 17.5 : 16.5,
                                  height: 1.6,
                                  fontWeight: FontWeight.bold,
                                  color: isCoptic
                                      ? CopticColors.ivoryText
                                      : accentColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '— ${verse.reference}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isCoptic
                                      ? CopticColors.goldAccent
                                      : textColor.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: () {
                                  showVerseCommentarySheet(
                                    context,
                                    bookName: verse.bookName,
                                    chapterNumber: verse.chapterNumber,
                                    initialVerses: [verse.verseNumber],
                                    initialVerseText: verse.verse,
                                  );
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: accentColor.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_stories_rounded,
                                        size: 13,
                                        color: accentColor,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'تفسير الآية',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color: accentColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (isCoptic) ...[
                                const SizedBox(height: 4),
                                const GoldenCrossDivider(
                                  crossWidth: 9,
                                  crossHeight: 14,
                                  lineWidth: 32,
                                  color: CopticColors.goldAccent,
                                ),
                              ],
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Divider
                    Container(
                      height: 1,
                      margin: const EdgeInsets.only(top: 6, bottom: 8),
                      color: isCoptic
                          ? const Color(0x33E5B56A)
                          : (isDark
                                ? const Color(0x22FFFFFF)
                                : const Color(0x22000000)),
                    ),

                    // Compact Action Bar Under the Verse
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _compactVerseAction(
                          icon: Icons.menu_book,
                          label: 'الأصحاح',
                          textColor: textColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReadingScreen(
                                  bookName: verse.bookName,
                                  chapterNumber: verse.chapterNumber,
                                  initialVerse: verse.verseNumber,
                                ),
                              ),
                            ).then((_) {
                              if (mounted) setState(() {});
                            });
                          },
                        ),
                        _compactVerseAction(
                          icon: isFav ? Icons.favorite : Icons.favorite_border,
                          iconColor: isFav ? const Color(0xFFE53935) : null,
                          label: 'المفضلة',
                          textColor: textColor,
                          onTap: () async {
                            await AppData.toggleFavorite(
                              book: verse.bookName,
                              chapter: verse.chapterNumber,
                              verse: verse.verseNumber,
                              text: verse.verse,
                            );
                            setState(() {});
                          },
                        ),
                        _compactVerseAction(
                          icon: Icons.image_outlined,
                          label: 'صورة',
                          textColor: textColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VerseImageMakerScreen(
                                  initialText: verse.verse,
                                  initialReference: verse.reference,
                                  initialBook: verse.bookName,
                                  initialChapter: verse.chapterNumber,
                                ),
                              ),
                            );
                          },
                        ),
                        _compactVerseAction(
                          icon: Icons.edit_note,
                          label: 'تأمل',
                          textColor: textColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditMeditationScreen(
                                  initialVerse: verse.verse,
                                  initialReference: verse.reference,
                                  initialBook: verse.bookName,
                                  initialChapter: verse.chapterNumber,
                                ),
                              ),
                            ).then((_) {
                              if (mounted) setState(() {});
                            });
                          },
                        ),
                        _compactVerseAction(
                          customIcon: VectorCrossIcon(
                            size: 17,
                            color: isCoptic
                                ? CopticColors.goldAccent
                                : const Color(0xFFE78132),
                          ),
                          label: 'صيدلية',
                          textColor: textColor,
                          onTap: () => _showDailyVerseToPharmacySheet(verse),
                        ),
                        _compactVerseAction(
                          icon: Icons.share,
                          label: 'مشاركة',
                          textColor: textColor,
                          onTap: () {
                            final text =
                                '« ${verse.verse} »\n(${verse.reference})\n\nآية اليوم عبر تطبيق My Bible 🕊️';
                            Share.share(text);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );

              return cardChild;
            },
          ),
        ),
        const SizedBox(height: 6),
        // Swipe hint
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.swipe_rounded,
              size: 13,
              color: isCoptic
                  ? CopticColors.goldAccent.withValues(alpha: 0.6)
                  : (isDark ? Colors.white38 : const Color(0x998B6A3E)),
            ),
            const SizedBox(width: 4),
            Text(
              monthItems.length == 1
                  ? 'آية اليوم لهذا الشهر الجديد 🌟'
                  : (_versePageIndex == 0
                        ? 'آية اليوم 🌟 (اسحب لليسار لآيات الشهر السابقة 👈)'
                        : 'آية ${_versePageIndex + 1} من ${monthItems.length} لهذا الشهر'),
              style: TextStyle(
                fontSize: 11,
                color: isCoptic
                    ? CopticColors.goldAccent.withValues(alpha: 0.6)
                    : (isDark ? Colors.white38 : const Color(0x998B6A3E)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _compactVerseAction({
    IconData? icon,
    Widget? customIcon,
    Color? iconColor,
    required String label,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    final isCoptic = AppData.copticTheme;
    final defaultColor = isCoptic
        ? CopticColors.goldAccent
        : const Color(0xFFE78132);
    final color = iconColor ?? defaultColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            customIcon ?? Icon(icon, size: 18, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: textColor.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDailyVerseToPharmacySheet(DailyVerse dailyVerse) {
    showAddToPharmacySheet(
      context,
      verseText: dailyVerse.verse,
      reference: dailyVerse.reference,
      bookName: dailyVerse.bookName,
      chapterNumber: dailyVerse.chapterNumber,
    );
  }

  void _continueReading(BuildContext context) {
    final book = AppData.getCurrentBook();
    final chapter = AppData.getCurrentChapter();
    final verse = AppData.getCurrentVerse();

    if (book == null || chapter == null) {
      final plan = ReadingPlanService.getActivePlan();
      final day = ReadingPlanService.getCurrentDay(plan);
      final defaultBook = day.readings.isNotEmpty
          ? day.readings.first.book
          : 'متى';
      final defaultChapter = day.readings.isNotEmpty
          ? day.readings.first.chapter
          : 1;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReadingScreen(
            bookName: defaultBook,
            chapterNumber: defaultChapter,
            initialVerse: 1,
          ),
        ),
      ).then((_) {
        if (mounted) setState(() {});
      });
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingScreen(
          bookName: book,
          chapterNumber: chapter,
          initialVerse: verse,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }
}
