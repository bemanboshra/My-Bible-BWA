import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/meditations_data.dart';
import '../models/meditation.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import 'edit_meditation_screen.dart';
import 'reading_screen.dart';
import 'verse_image_maker_screen.dart';

const Color _accentColor = Color(0xFFE78132);

class MeditationsScreen extends StatefulWidget {
  final int initialTab;

  const MeditationsScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<MeditationsScreen> createState() => _MeditationsScreenState();
}

class _MeditationsScreenState extends State<MeditationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'الكل';
  late Meditation _todayMeditation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    _todayMeditation = MeditationsData.getTodayMeditation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shareMeditation(Meditation med) {
    final buffer = StringBuffer();
    buffer.writeln('✨ ${med.title}');
    if (med.verse.isNotEmpty) {
      buffer.writeln('📖 "${med.verse}"');
      if (med.verseReference.isNotEmpty) {
        buffer.writeln('(${med.verseReference})');
      }
    }
    buffer.writeln('\n🕊️ التأمل:\n${med.content}');
    if (med.prayer.isNotEmpty) {
      buffer.writeln('\n🙏 صلاة:\n${med.prayer}');
    }
    buffer.writeln('\nمن تطبيق My Bible ✝️🕊️');
    Share.share(buffer.toString());
  }

  void _openImageMaker(Meditation med) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerseImageMakerScreen(
          initialText: med.verse.isNotEmpty ? med.verse : med.content,
          initialReference: med.verseReference,
          initialBook: med.bookName,
          initialChapter: med.chapterNumber,
        ),
      ),
    );
  }

  void _openReadingScreen(Meditation med) {
    if (med.bookName.isEmpty) return;
    int? verseNum;
    final refParts = med.verseReference.split(':');
    if (refParts.length > 1) {
      verseNum = int.tryParse(refParts[1].trim().split(RegExp(r'[\s\-]')).first);
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingScreen(
          bookName: med.bookName,
          chapterNumber: med.chapterNumber,
          initialVerse: verseNum,
        ),
      ),
    );
  }

  void _openEditorForNew() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditMeditationScreen(),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openEditorForEdit(Meditation med) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMeditationScreen(existingMeditation: med),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _quoteCuratedMeditation(Meditation med) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMeditationScreen(
          initialVerse: med.verse,
          initialReference: med.verseReference,
          initialBook: med.bookName,
          initialChapter: med.chapterNumber,
          existingMeditation: Meditation(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'تأمل في ${med.verseReference}',
            verse: med.verse,
            verseReference: med.verseReference,
            bookName: med.bookName,
            chapterNumber: med.chapterNumber,
            content: med.content,
            prayer: med.prayer,
            category: med.category,
            createdAt: DateTime.now(),
            isUserCreated: true,
          ),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _deleteUserMeditation(Meditation med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف التأمل'),
          content: Text('هل أنت متأكد من رغبتك في حذف "${med.title}"؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await AppData.deleteUserMeditation(med.id);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف التأمل')),
        );
      }
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final accentColor =
        isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);

    final userMedsCount = AppData.userMeditations.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? Colors.transparent
              : (isDark ? const Color(0xFF171A1F) : const Color(0xFFF4EBDD)),
          appBar: AppBar(
            title: const Text('التأملات الروحية 📖'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark
                    ? const Color(0xDD2C3338)
                    : const Color.fromARGB(255, 150, 124, 88)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                    ? const Color(0xFFF1EDE5)
                    : const Color.fromARGB(255, 76, 52, 37)),
            elevation: 0,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: isCoptic
                  ? const Color(0xFFE5B56A)
                  : const Color(0xFFFFF0D0),
              indicatorWeight: 3,
              labelColor: isCoptic
                  ? const Color(0xFFFFF7E8)
                  : const Color(0xFFFFF0D0),
              unselectedLabelColor: isCoptic
                  ? CopticColors.subGoldText.withValues(alpha: 0.6)
                  : (isDark ? Colors.white60 : const Color(0xFFE0D4C3)),
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              tabs: [
                Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.edit_note, size: 20),
                        const SizedBox(width: 6),
                        Text('دفتر تأملاتي ($userMedsCount)'),
                      ],
                    ),
                  ),
                ),
                const Tab(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wb_sunny_outlined, size: 18),
                        SizedBox(width: 6),
                        Text('تأملات يومية 🌟'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: _tabController.index == 0
              ? FloatingActionButton.extended(
                  backgroundColor: isCoptic
                      ? const Color(0xFFD4AF37)
                      : const Color(0xCC6D4C41),
                  foregroundColor: isCoptic
                      ? const Color(0xFF140E0A)
                      : const Color(0xFFFFF0D0),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'كتابة تأمل جديد',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openEditorForNew,
                )
              : null,
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildUserMeditationsTab(isDark, textColor, accentColor),
              _buildCuratedMeditationsTab(isDark, textColor, accentColor),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // TAB 1: USER'S PERSONAL JOURNAL (دفتر تأملاتي)
  // =====================================================
  Widget _buildUserMeditationsTab(
      bool isDark, Color textColor, Color accentColor) {
    final list = AppData.userMeditations;

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0x22FFFFFF)
                      : const Color(0x228B6A3E),
                ),
                child: const Icon(
                  Icons.auto_stories,
                  size: 56,
                  color: Color(0xFFE78132),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'دفتر تأملاتك الروحية فارغ حالياً',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'أثناء قراءتك لأي إصحاح، حدّد أي آية واضغط «تأمل» لتكتب ما لمس قلبك بيدك وتحفظه، أو اضغط الزر بالأسفل لكتابة تأمل جديد الآن!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: textColor.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xCC6D4C41),
                  foregroundColor: const Color(0xFFFFF0D0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.edit, size: 20),
                label: const Text(
                  'اكتب أول تأمل لك الآن ✍️',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                onPressed: _openEditorForNew,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final med = list[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildUserMeditationCard(med, isDark, textColor, accentColor),
        );
      },
    );
  }

  Widget _buildUserMeditationCard(
    Meditation med,
    bool isDark,
    Color textColor,
    Color accentColor,
  ) {
    final isCoptic = AppData.copticTheme;
    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark
            ? const Color.fromARGB(68, 122, 250, 239)
            : const Color(0x668B6A3E));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: isCoptic ? 1.2 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 5),
            color: Color(0x18000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category tag + Date + Delete Button
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  med.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (med.createdAt != null)
                Text(
                  _formatDate(med.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: textColor.withValues(alpha: 0.55),
                  ),
                ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 20),
                color: Colors.redAccent.withValues(alpha: 0.8),
                tooltip: 'حذف التأمل',
                onPressed: () => _deleteUserMeditation(med),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Title
          Text(
            med.title,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),

          // Verse Box (if present)
          if (med.verse.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0x33000000) : const Color(0x1F8B6A3E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '«${med.verse}»',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                      color: _accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (med.verseReference.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        med.verseReference,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // User's Handwritten Content
          Text(
            med.content,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.7,
              color: textColor.withValues(alpha: 0.95),
            ),
          ),

          // Prayer (if present)
          if (med.prayer.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0x221B3B36)
                    : const Color(0x153A6B5C),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.spa_outlined, color: Colors.teal, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      med.prayer,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color:
                            isDark ? Colors.tealAccent : const Color(0xFF235A4B),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Action Buttons: Edit / Image Maker / Bible Chapter / Share
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentColor,
                  side: const BorderSide(color: _accentColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: const Icon(Icons.edit, size: 15),
                label: const Text(
                  'تعديل ✏️',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _openEditorForEdit(med),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: const Icon(Icons.image_outlined, size: 15),
                label: const Text(
                  'صورة 🖼️',
                  style: TextStyle(fontSize: 12),
                ),
                onPressed: () => _openImageMaker(med),
              ),
              if (med.bookName.isNotEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  icon: const Icon(Icons.menu_book, size: 15),
                  label: const Text(
                    'الأصحاح 📖',
                    style: TextStyle(fontSize: 12),
                  ),
                  onPressed: () => _openReadingScreen(med),
                ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCC6D4C41),
                  foregroundColor: const Color(0xFFFFF0D0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.share, size: 16),
                tooltip: 'مشاركة التأمل',
                onPressed: () => _shareMeditation(med),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // TAB 2: CURATED INSPIRING MEDITATIONS (تأملات يومية)
  // =====================================================
  Widget _buildCuratedMeditationsTab(
      bool isDark, Color textColor, Color accentColor) {
    final filteredList = _selectedCategory == 'الكل'
        ? MeditationsData.meditations
        : MeditationsData.meditations
            .where((m) => m.category == _selectedCategory)
            .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // TODAY'S FEATURED MEDITATION
        Row(
          children: [
            const Icon(Icons.wb_sunny_rounded, color: _accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'تأمل اليوم المتجدد',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildCuratedCard(_todayMeditation, isFeatured: true),

        const SizedBox(height: 24),

        // CATEGORIES FILTER
        Row(
          children: [
            const Icon(Icons.category_outlined, color: _accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'مكتبة التأملات بالموضوعات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: MeditationsData.getCategories().map((cat) {
              final isSelected = cat == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: const Color(0xCC6D4C41),
                  backgroundColor: isDark
                      ? const Color(0x22FFFFFF)
                      : const Color(0x228B6A3E),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? const Color(0xFFFFF0D0)
                        : (isDark ? Colors.white70 : Colors.brown),
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = cat);
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // LIST OF CURATED MEDITATIONS
        ...filteredList.map((med) {
          if (med.id == _todayMeditation.id && _selectedCategory == 'الكل') {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: _buildCuratedCard(med, isFeatured: false),
          );
        }),
      ],
    );
  }

  Widget _buildCuratedCard(Meditation med, {required bool isFeatured}) {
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
    final accentColor =
        isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isFeatured ? accentColor.withValues(alpha: 0.8) : borderColor,
          width: isFeatured ? 1.5 : (isCoptic ? 1.2 : 1),
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 16,
            offset: Offset(0, 6),
            color: Color(0x22000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  med.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _accentColor,
                  ),
                ),
              ),
              const Spacer(),
              if (isFeatured)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.star, size: 14, color: Colors.green),
                      SizedBox(width: 4),
                      Text(
                        'اليوم',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            med.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),

          // Verse Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x33000000) : const Color(0x1F8B6A3E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${med.verse}"',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    med.verseReference,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Text(
            med.content,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.7,
              color: textColor.withValues(alpha: 0.9),
            ),
          ),

          const SizedBox(height: 12),

          // Prayer Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x221B3B36) : const Color(0x153A6B5C),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.spa_outlined, color: Colors.teal, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    med.prayer,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.6,
                      color: isDark ? Colors.tealAccent : const Color(0xFF235A4B),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Buttons: Quote & Edit into My Journal / Read / Image / Share
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.edit_note, size: 16),
                label: const Text(
                  'اقتباس وتعديل ✍️',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _quoteCuratedMeditation(med),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.menu_book, size: 15),
                label: const Text(
                  'الأصحاح',
                  style: TextStyle(fontSize: 11.5),
                ),
                onPressed: () => _openReadingScreen(med),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.image_outlined, size: 15),
                label: const Text(
                  'صورة',
                  style: TextStyle(fontSize: 11.5),
                ),
                onPressed: () => _openImageMaker(med),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCC6D4C41),
                  foregroundColor: const Color(0xFFFFF0D0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.share, size: 16),
                tooltip: 'مشاركة التأمل',
                onPressed: () => _shareMeditation(med),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
