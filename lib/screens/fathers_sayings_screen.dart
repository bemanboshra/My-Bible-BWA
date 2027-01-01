import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/fathers_sayings_data.dart';
import '../models/father_saying.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import 'reading_screen.dart';
import 'verse_image_maker_screen.dart';

class FathersSayingsScreen extends StatefulWidget {
  const FathersSayingsScreen({super.key});

  @override
  State<FathersSayingsScreen> createState() => _FathersSayingsScreenState();
}

class _FathersSayingsScreenState extends State<FathersSayingsScreen> {
  String _selectedTopic = 'الكل';
  late FatherSaying _todaySaying;

  @override
  void initState() {
    super.initState();
    _todaySaying = FathersSayingsData.getTodaySaying();
  }

  void _shareSaying(FatherSaying s) {
    final text = '''
📜 من أقوال الآباء والقديسين:
« ${s.saying} »
— ${s.saintName} (${s.saintTitle})

${s.relatedVerse != null ? '📖 شاهد كتابي: ${s.relatedVerse}\n' : ''}عبر تطبيق My Bible 🕊️
''';
    Share.share(text);
  }

  void _openImageMaker(FatherSaying s) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerseImageMakerScreen(
          initialText: s.saying,
          initialReference: s.saintName,
          initialBook: s.bookName,
          initialChapter: s.chapterNumber,
        ),
      ),
    );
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

    final filteredList = _selectedTopic == 'الكل'
        ? FathersSayingsData.sayings
        : FathersSayingsData.sayings
            .where((s) => s.topic == _selectedTopic)
            .toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: const Text('أقوال الآباء والقديسين 📜'),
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
          ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Daily Saying Banner
            Row(
              children: [
                Icon(Icons.wb_sunny_rounded, color: accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'قول اليوم المبارك',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildSayingCard(_todaySaying, isFeatured: true),

            const SizedBox(height: 22),

            // Topic Filters
            Row(
              children: [
                Icon(Icons.bookmark_outline_rounded,
                    color: accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'تصفح بحسب الموضوع',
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
                children: FathersSayingsData.getTopics().map((t) {
                  final isSelected = t == _selectedTopic;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ChoiceChip(
                      label: Text(t),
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
                          setState(() => _selectedTopic = t);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // All Sayings List
            ...filteredList.map((saying) {
              if (saying.id == _todaySaying.id && _selectedTopic == 'الكل') {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 14.0),
                child: _buildSayingCard(saying, isFeatured: false),
              );
            }),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSayingCard(FatherSaying s, {required bool isFeatured}) {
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
          width: isFeatured ? 1.5 : 1,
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
          // Header: Saint Name & Topic
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_pin_rounded,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.saintName,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      s.saintTitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: textColor.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0x33000000)
                      : const Color(0x228B6A3E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  s.topic,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: textColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // The Saying text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x33000000) : const Color(0x1F8B6A3E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              '« ${s.saying} »',
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFFFFE8D1) : const Color(0xFF6D4C41),
              ),
            ),
          ),

          if (s.relatedVerse != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.link_rounded, size: 15, color: accentColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.relatedVerse!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: textColor.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),

          // Actions
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (s.bookName != null && s.chapterNumber != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.menu_book, size: 16),
                  label: const Text('الأصحاح', style: TextStyle(fontSize: 12)),
                  onPressed: () {
                    int? verseNum;
                    final relVerse = s.relatedVerse;
                    if (relVerse != null) {
                      final refParts = relVerse.split(':');
                      if (refParts.length > 1) {
                        verseNum = int.tryParse(refParts[1]
                            .trim()
                            .split(RegExp(r'[\s\-]'))
                            .first
                            .replaceAll(RegExp(r'[^\d]'), ''));
                      }
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReadingScreen(
                          bookName: s.bookName!,
                          chapterNumber: s.chapterNumber!,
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.image_outlined, size: 16),
                label: const Text('صورة', style: TextStyle(fontSize: 12)),
                onPressed: () => _openImageMaker(s),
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
                tooltip: 'مشاركة المقولة',
                onPressed: () => _shareSaying(s),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

