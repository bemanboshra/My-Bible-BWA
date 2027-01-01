import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/bible_pharmacy_data.dart';
import '../models/pharmacy_category.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import '../widgets/add_feeling_sheet.dart';
import 'reading_screen.dart';
import 'verse_image_maker_screen.dart';

class BiblePharmacyScreen extends StatefulWidget {
  final String? initialCategoryId;

  const BiblePharmacyScreen({
    super.key,
    this.initialCategoryId,
  });

  @override
  State<BiblePharmacyScreen> createState() => _BiblePharmacyScreenState();
}

class _BiblePharmacyScreenState extends State<BiblePharmacyScreen> {
  PharmacyCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null) {
      for (final cat in BiblePharmacyData.categories) {
        if (cat.id == widget.initialCategoryId) {
          _selectedCategory = cat;
          break;
        }
      }
    }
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
    final accentColor =
        isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: PopScope(
          canPop: _selectedCategory == null,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_selectedCategory != null) {
              setState(() => _selectedCategory = null);
            }
          },
          child: Scaffold(
            backgroundColor: isCoptic ? Colors.transparent : null,
            appBar: AppBar(
              title: Text(
                _selectedCategory == null
                    ? 'صيدلية الآيات 🕊️'
                    : _selectedCategory!.title,
              ),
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
              leading: _selectedCategory != null
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => setState(() => _selectedCategory = null),
                    )
                  : null,
              actions: [
                if (_selectedCategory == null)
                  IconButton(
                    icon: const Icon(Icons.add_rounded, size: 28),
                    tooltip: 'إضافة شعور جديد',
                    onPressed: () async {
                      final newCat = await showAddFeelingSheet(
                        context,
                        isDark: isDark,
                        isCoptic: isCoptic,
                      );
                      if (newCat != null && mounted) {
                        setState(() {});
                      }
                    },
                  ),
              ],
            ),
            body: _selectedCategory == null
                ? _buildCategoriesList(
                    cardBg, borderColor, textColor, accentColor, isCoptic)
                : _buildVersesList(_selectedCategory!, cardBg, borderColor,
                    textColor, accentColor),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesList(
    Color cardBg,
    Color borderColor,
    Color textColor,
    Color accentColor,
    bool isCoptic,
  ) {
    final isDark = AppData.darkMode;
    final allCats = AppData.getAllPharmacyCategories();

    return RepaintBoundary(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allCats.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            // Intro Banner
            return Container(
              margin: const EdgeInsets.only(bottom: 18),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 12,
                    offset: Offset(0, 4),
                    color: Color(0x18000000),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.healing_rounded,
                      color: accentColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'بماذا تشعر الآن؟',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'اختر حالتك واستقبل جرعة سلام ورجاء من كلمة الله لقلبك',
                          style: TextStyle(
                            fontSize: 12,
                            color: textColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          if (index == allCats.length + 1) {
            // Luxurious Add Feeling Button
            return Container(
              margin: const EdgeInsets.only(top: 6, bottom: 24),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    final newCat = await showAddFeelingSheet(
                      context,
                      isDark: isDark,
                      isCoptic: isCoptic,
                    );
                    if (newCat != null && mounted) {
                      setState(() {});
                    }
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: isCoptic
                          ? const Color(0x33E5B56A)
                          : accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isCoptic
                            ? const Color(0x88E5B56A)
                            : accentColor.withValues(alpha: 0.45),
                        width: isCoptic ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: isCoptic
                                ? const Color(0xFF140E0A)
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'إضافة شعور جديد للصيدلية 🕊️',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          final cat = allCats[index - 1];
          final versesCount = AppData.getVersesCountForCategory(cat.id);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0x22FFFFFF)
                      : const Color(0x228B6A3E),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  cat.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              title: Text(
                cat.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              subtitle: Text(
                '${cat.subtitle} ($versesCount آيات)',
                style: TextStyle(
                  fontSize: 11.5,
                  color: textColor.withValues(alpha: 0.65),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (cat.isCustom)
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 19, color: Colors.redAccent),
                      tooltip: 'حذف الشعور',
                      onPressed: () => _deleteCustomCategory(cat),
                    ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: textColor.withValues(alpha: 0.4),
                  ),
                ],
              ),
              onTap: () {
                setState(() => _selectedCategory = cat);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildVersesList(
    PharmacyCategory cat,
    Color cardBg,
    Color borderColor,
    Color textColor,
    Color accentColor,
  ) {
    final verses = AppData.getVersesForCategory(cat.id);

    return RepaintBoundary(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: verses.isEmpty ? 2 : verses.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: accentColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${cat.emoji} ${cat.title} (${verses.length} آيات تعزية)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            );
          }

          if (verses.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 40.0, horizontal: 20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(cat.emoji, style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(
                      'لا توجد آيات مضافة في شعور "${cat.title}" بعد',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تقدر تضيف آيات للشعور ده عن طريق تحديد أي آية من صفحة القراءة والضغط على "صيدلية الآيات" 🌿',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final v = verses[index - 1];
          return _buildVerseCard(
              v, cardBg, borderColor, textColor, accentColor);
        },
      ),
    );
  }

  Widget _buildVerseCard(
    PharmacyVerse v,
    Color cardBg,
    Color borderColor,
    Color textColor,
    Color accentColor,
  ) {
    final isDark = AppData.darkMode;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: v.isUserAdded ? accentColor.withValues(alpha: 0.7) : borderColor,
          width: v.isUserAdded ? 1.4 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 5),
            color: Color(0x1A000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag if user added
          if (v.isUserAdded) ...[
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.person_outline, size: 13, color: Color(0xFFE78132)),
                      SizedBox(width: 4),
                      Text(
                        'آية مضافة بواسطتك',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE78132),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.delete_outline,
                      size: 18, color: Colors.redAccent),
                  tooltip: 'حذف الآية من هذا الشعور',
                  onPressed: () => _deleteUserVerse(v),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],

          // Verse text
          Text(
            '« ${v.verse} »',
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 231, 129, 50),
            ),
          ),
          const SizedBox(height: 8),

          // Reference
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              v.reference,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: textColor.withValues(alpha: 0.8),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Reflection Note Box with Edit Option
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x33000000) : const Color(0x1F8B6A3E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0x22FFFFFF) : const Color(0x15000000),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite_rounded,
                        size: 15, color: Colors.pinkAccent),
                    const SizedBox(width: 6),
                    Text(
                      'روشتة الآية وتأملها:',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _editVerseNote(v),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit, size: 13, color: accentColor),
                            const SizedBox(width: 3),
                            Text(
                              'تعديل ✏️',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  v.reflectionNote,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: textColor.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action buttons: Read in Bible / Design Image / Share
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.menu_book, size: 16),
                label: const Text('الأصحاح', style: TextStyle(fontSize: 12)),
                onPressed: () {
                  int? verseNum;
                  final refParts = v.reference.split(':');
                  if (refParts.length > 1) {
                    verseNum = int.tryParse(
                        refParts[1].trim().split(RegExp(r'[\s\-]')).first);
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReadingScreen(
                        bookName: v.bookName,
                        chapterNumber: v.chapterNumber,
                        initialVerse: verseNum,
                      ),
                    ),
                  );
                },
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.image_outlined, size: 16),
                label: const Text('صورة', style: TextStyle(fontSize: 12)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VerseImageMakerScreen(
                        initialText: v.verse,
                        initialReference: v.reference,
                        initialBook: v.bookName,
                        initialChapter: v.chapterNumber,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCC6D4C41),
                  foregroundColor: const Color(0xFFFFF0D0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.share, size: 18),
                tooltip: 'مشاركة الآية',
                onPressed: () {
                  final text =
                      '« ${v.verse} »\n(${v.reference})\n\n🕊️ روشتة الآية:\n${v.reflectionNote}\n\nعبر صيدلية الآيات - تطبيق My Bible 🕊️';
                  Share.share(text);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editVerseNote(PharmacyVerse v) async {
    final controller = TextEditingController(text: v.reflectionNote);
    final isDark = AppData.darkMode;
    const accentColor = Color(0xFFE78132);

    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor:
              isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(
            children: [
              const Icon(Icons.edit_note, color: accentColor, size: 24),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'تعديل روشتة / تأمل الآية',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '« ${v.verse} » (${v.reference})',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1E22) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? const Color(0x445D8B87)
                        : const Color(0x668B6A3E),
                    width: 1.2,
                  ),
                ),
                child: TextField(
                  controller: controller,
                  maxLines: 4,
                  cursorColor: accentColor,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFF1EDE5)
                        : const Color(0xFF2C1E14),
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.all(12),
                    hintText: 'اكتب تأملك أو الروشتة الروحية لهذه الآية...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white38 : const Color(0x88764622),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('حفظ التعديل'),
            ),
          ],
        ),
      ),
    );

    if (updated != null && mounted) {
      await AppData.setPharmacyNote(
          v.bookName, v.chapterNumber, v.reference, updated);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ التعديل بنجاح 🌿'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteUserVerse(PharmacyVerse v) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف الآية من الصيدلية'),
          content: Text('هل تريد إزالة الآية (${v.reference}) من هذا الشعور؟'),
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

    if (confirmed == true && mounted) {
      await AppData.deleteUserPharmacyVerse(v.id);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الآية من الصيدلية')),
      );
    }
  }

  Future<void> _openAddFeelingDialog(
    Color cardBg,
    Color borderColor,
    Color textColor,
    Color accentColor,
    bool isCoptic,
  ) async {
    final newCat = await showAddFeelingSheet(
      context,
      isDark: AppData.darkMode,
      isCoptic: isCoptic,
    );
    if (newCat != null && mounted) {
      setState(() {});
    }
  }

  Future<void> _deleteCustomCategory(PharmacyCategory cat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('حذف شعور "${cat.title}" ${cat.emoji}'),
          content: const Text(
            'هل أنت متأكد من حذف هذا الشعور وجميع الآيات المضافة بداخله؟',
          ),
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

    if (confirmed == true && mounted) {
      await AppData.deleteCustomPharmacyCategory(cat.id);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حذف شعور "${cat.title}"')),
      );
    }
  }
}
