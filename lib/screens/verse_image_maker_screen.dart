import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../data/daily_verses_data.dart';
import '../services/app_data.dart';
import '../services/verse_image_saver.dart';
import '../widgets/coptic_glass.dart';

enum CardThemePreset {
  classicBeige,
  royalDark,
  warmWood,
  pureLight,
}

enum CardAspectRatio {
  story, // 9:16
  square, // 1:1
}

class VerseImageMakerScreen extends StatefulWidget {
  final String? initialText;
  final String? initialReference;
  final String? initialBook;
  final int? initialChapter;

  const VerseImageMakerScreen({
    super.key,
    this.initialText,
    this.initialReference,
    this.initialBook,
    this.initialChapter,
  });

  @override
  State<VerseImageMakerScreen> createState() => _VerseImageMakerScreenState();
}

class _VerseImageMakerScreenState extends State<VerseImageMakerScreen> {
  final GlobalKey _repaintKey = GlobalKey();

  late TextEditingController _textController;
  late TextEditingController _refController;

  CardThemePreset _selectedTheme = CardThemePreset.classicBeige;
  String? _selectedBgImage;
  double _bgDarkness = 0.45;
  double _bgBlur = 0.0;
  late String _selectedFontFamily;
  CardAspectRatio _aspectRatio = CardAspectRatio.story;
  double _fontSize = 20.0;
  bool _isGenerating = false;
  bool _isSavingToGallery = false;

  static const List<Map<String, String>> _photoBackgrounds = [
    // 1. صلبان وفداء ✝️
    {
      'id': 'assets/images/card_bg_empty_tomb.jpg',
      'title': 'القيامة والقبر',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_crown_crosses.jpg',
      'title': 'إكليل الشوك',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_cross_candle.jpg',
      'title': 'صليب وشمعة',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_cross_sprout.jpg',
      'title': 'صليب ونبتة',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_bible_mountain.jpg',
      'title': 'إنجيل وجبل',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_knight_christ.jpg',
      'title': 'في حضرة المسيح',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_knight_texture.jpg',
      'title': 'توبة وفداء',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_walking_with_christ.jpg',
      'title': 'السير مع المسيح',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_cross_contemplation.jpg',
      'title': 'تأمل عند الصليب',
      'category': 'cross',
    },
    {
      'id': 'assets/images/card_bg_prayer_field_cross.jpg',
      'title': 'صلاة في البرية',
      'category': 'cross',
    },

    // 2. أديرة ورهبنة ⛪
    {
      'id': 'assets/images/card_bg_two_coptic_monks.jpg',
      'title': 'رهبان في التسبحة',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_censer.jpg',
      'title': 'راهب والمجمرة',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_prayer.jpg',
      'title': 'صلاة وهيكل',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_arch.jpg',
      'title': 'راهب في الرواق',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_cave_sanctuary.jpg',
      'title': 'مغارة وهيكل',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_desert.jpg',
      'title': 'راهب وبرية',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_candle.jpg',
      'title': 'تسبحة وشموع',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_bowing.jpg',
      'title': 'خشوع في المخدع',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_rosary.jpg',
      'title': 'راهب والمسبحة',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_orans_prayer.jpg',
      'title': 'صلاة وشفاعة',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_wilderness_walk.jpg',
      'title': 'سياحة في البرية',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_prayer_saint_bw.jpg',
      'title': 'أمام القديس (أبيض وأسود)',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_monk_prayer_saint_color.jpg',
      'title': 'أمام القديس (ألوان)',
      'category': 'monastery',
    },
    {
      'id': 'assets/images/card_bg_cathedral.jpg',
      'title': 'كاتدرائية ونور',
      'category': 'monastery',
    },

    // 3. شموع وأيقونات ونور 🕯️
    {
      'id': 'assets/images/card_bg_virgin_mary_icon.jpg',
      'title': 'أيقونة العذراء وشمعة',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_candle_dark.jpg',
      'title': 'شمعة وظلام',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_bible_icon.jpg',
      'title': 'إنجيل وأيقونة',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_bible_glow.jpg',
      'title': 'إنجيل مضيء',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_bible_divine_light.jpg',
      'title': 'إنجيل ونور سماوي',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_bible_candle_study.jpg',
      'title': 'إنجيل وشمعة خافتة',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_bible_dark_glow.jpg',
      'title': 'سراج لرجلي كلامك',
      'category': 'candles',
    },
    {
      'id': 'assets/images/card_bg_stained_glass.jpg',
      'title': 'زجاج معشق',
      'category': 'candles',
    },

    // 4. سماء ومخطوطات ورجاء 🕊️
    {
      'id': 'assets/images/card_bg_doves_dark.jpg',
      'title': 'حمائم السلام (داكن)',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_doves_burgundy.jpg',
      'title': 'حمائم السلام (خمري)',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_parchment_quill.jpg',
      'title': 'مخطوطة وريشة',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_old_parchment.jpg',
      'title': 'رق عتيق ومحبرة',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_bible_morning_sun.jpg',
      'title': 'إنجيل وشمس الصباح',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_path_rays.jpg',
      'title': 'طريق ونور',
      'category': 'nature',
    },
    {
      'id': 'assets/images/card_bg_church_sky.jpg',
      'title': 'منارة وسماء',
      'category': 'nature',
    },
  ];

  static const List<Map<String, String>> _availableFonts = [
    {'id': 'amiri', 'name': 'أميري (نسخ)'},
    {'id': 'cairo', 'name': 'القاهرة'},
    {'id': 'scheherazade', 'name': 'شهرزاد'},
    {'id': 'almarai', 'name': 'المراعي'},
    {'id': 'tajawal', 'name': 'تجوال'},
    {'id': 'noto_naskh', 'name': 'نوتو نسخ'},
    {'id': 'el_messiri', 'name': 'المسيري'},
    {'id': 'changa', 'name': 'تشانجا'},
    {'id': 'aref_ruqaa', 'name': 'عارف رقعة'},
    {'id': 'system', 'name': 'الافتراضي'},
  ];

  @override
  void initState() {
    super.initState();
    final today = DailyVersesData.getVerseForToday();
    _textController = TextEditingController(
      text: widget.initialText ?? today.verse,
    );
    _refController = TextEditingController(
      text: widget.initialReference ?? today.reference,
    );
    _selectedFontFamily = AppData.bibleFontFamily;
  }

  @override
  void dispose() {
    _textController.dispose();
    _refController.dispose();
    super.dispose();
  }

  Future<void> _saveToGallery() async {
    setState(() => _isSavingToGallery = true);

    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('لم نتمكن من الوصول للتصميم');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('فشل في تصدير الصورة');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final fileName =
          'bible_verse_${DateTime.now().millisecondsSinceEpoch}.png';

      final successMessage = await saveVerseImageToDevice(pngBytes, fileName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    successMessage,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingToGallery = false);
      }
    }
  }

  Future<void> _shareImage() async {
    setState(() => _isGenerating = true);

    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('لم نتمكن من الوصول للتصميم');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('فشل في تصدير الصورة');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final fileName =
          'bible_verse_${DateTime.now().millisecondsSinceEpoch}.png';

      await shareVerseImageBytes(
        pngBytes,
        fileName,
        '${_textController.text}\n(${_refController.text})\nعبر تطبيق My Bible 🕊️',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء المشاركة: $e'),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  void _copyText() {
    final text =
        '${_textController.text}\n(${_refController.text})\nعبر تطبيق My Bible 🕊️';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ النص بنجاح'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تعديل نص الآية والشاهد'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _textController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'نص الآية أو التأمل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _refController,
                  decoration: const InputDecoration(
                    labelText: 'الشاهد الكتابي (مثال: يوحنا 3:16)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {});
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openBackgroundGallerySheet() {
    String activeCategory = 'all';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isCoptic = AppData.copticTheme;
            final isDark = AppData.darkMode;
            final sheetBg = isCoptic
                ? const Color(0xFA140D07)
                : (isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
            final cardSurface = isCoptic
                ? const Color(0xB81E1208)
                : (isDark ? const Color(0xFF1D2227) : const Color(0xFFF3E9D6));
            final textColor = isCoptic
                ? CopticColors.ivoryText
                : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
            final accentColor =
                isCoptic ? CopticColors.brightGold : const Color(0xFFE78132);
            final borderColor = isCoptic
                ? const Color(0x99E5B56A)
                : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

            final filteredList = activeCategory == 'all'
                ? _photoBackgrounds
                : _photoBackgrounds
                    .where((bg) => bg['category'] == activeCategory)
                    .toList();

            final categories = [
              {'id': 'all', 'label': 'الكل (${_photoBackgrounds.length})'},
              {
                'id': 'cross',
                'label':
                    'صلبان وفداء (${_photoBackgrounds.where((bg) => bg['category'] == 'cross').length}) ✝️'
              },
              {
                'id': 'monastery',
                'label':
                    'أديرة ورهبنة (${_photoBackgrounds.where((bg) => bg['category'] == 'monastery').length}) ⛪'
              },
              {
                'id': 'candles',
                'label':
                    'شموع وأيقونات (${_photoBackgrounds.where((bg) => bg['category'] == 'candles').length}) 🕯️'
              },
              {
                'id': 'nature',
                'label':
                    'سماء ومخطوطات (${_photoBackgrounds.where((bg) => bg['category'] == 'nature').length}) 🕊️'
              },
            ];

            return Directionality(
              textDirection: TextDirection.rtl,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: sheetBg,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle
                      Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: borderColor.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      // Header Row
                      Row(
                        children: [
                          Icon(Icons.photo_library_rounded,
                              color: accentColor, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'معرض الخلفيات الروحية (${_photoBackgrounds.length} صورة)',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'اختر الخلفية المناسبة لأجواء ومود الآية',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: textColor.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: textColor),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),

                      Divider(
                        height: 14,
                        color: borderColor.withValues(alpha: 0.35),
                      ),

                      // Category Tabs
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((cat) {
                            final isSel = activeCategory == cat['id'];
                            return Padding(
                              padding: const EdgeInsets.only(left: 6.0),
                              child: ChoiceChip(
                                label: Text(cat['label']!),
                                selected: isSel,
                                onSelected: (_) {
                                  setSheetState(() {
                                    activeCategory = cat['id']!;
                                  });
                                },
                                selectedColor: accentColor,
                                backgroundColor: cardSurface,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSel
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSel
                                      ? (isCoptic
                                          ? const Color(0xFF1A1008)
                                          : Colors.white)
                                      : textColor,
                                ),
                                side: BorderSide(
                                  color: isSel
                                      ? accentColor
                                      : borderColor.withValues(alpha: 0.45),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 3-Column Image Grid
                      Expanded(
                        child: GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final bg = filteredList[index];
                            final isSelected = _selectedBgImage == bg['id'];

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedBgImage = bg['id'];
                                });
                                setSheetState(() {});
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? accentColor
                                        : borderColor.withValues(alpha: 0.4),
                                    width: isSelected ? 2.6 : 1.0,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: accentColor.withValues(
                                                alpha: 0.4),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        bg['id']!,
                                        fit: BoxFit.cover,
                                      ),
                                      // Dark bottom gradient for title readability
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 4),
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Color(0xDD000000),
                                              ],
                                            ),
                                          ),
                                          child: Text(
                                            bg['title']!,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check_circle_rounded,
                                              color: accentColor,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Bottom Action Buttons
                      Row(
                        children: [
                          if (_selectedBgImage != null)
                            Expanded(
                              flex: 1,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.redAccent,
                                  side: BorderSide(
                                    color: Colors.redAccent
                                        .withValues(alpha: 0.6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() => _selectedBgImage = null);
                                  setSheetState(() {});
                                },
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'إلغاء الصورة',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_selectedBgImage != null)
                            const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: isCoptic
                                    ? const Color(0xFF1A1008)
                                    : Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text(
                                'تأكيد وحفظ الاختيار',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final accentColor =
        isCoptic ? CopticColors.goldAccent : const Color(0xFFE78132);
    final primaryTextColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final secondaryTextColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white70 : const Color(0xFF7D5A40));
    final widgetCardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3));
    final widgetBorderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark
            ? const Color.fromARGB(68, 122, 250, 239)
            : const Color(0x668B6A3E));
    final chipSelectedColor =
        isCoptic ? const Color(0xB38C5B23) : const Color(0xCC6D4C41);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? const Color(0xD90C0704) // Deep warm Coptic veil for crystal-clear readability
              : null,
          appBar: AppBar(
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('صانع كروت الآيات 🖼️'),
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
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'تعديل النص',
              onPressed: _showEditDialog,
            ),
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              tooltip: 'نسخ النص',
              onPressed: _copyText,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Controls Row: Aspect Ratio
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    label: const Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('📱 ستوري (9:16)'),
                      ),
                    ),
                    selected: _aspectRatio == CardAspectRatio.story,
                    selectedColor: chipSelectedColor,
                    backgroundColor: widgetCardBg,
                    labelStyle: TextStyle(
                      color: _aspectRatio == CardAspectRatio.story
                          ? const Color(0xFFFFF0D0)
                          : secondaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _aspectRatio = CardAspectRatio.story);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    label: const Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('⏹️ بوست مربع (1:1)'),
                      ),
                    ),
                    selected: _aspectRatio == CardAspectRatio.square,
                    selectedColor: chipSelectedColor,
                    backgroundColor: widgetCardBg,
                    labelStyle: TextStyle(
                      color: _aspectRatio == CardAspectRatio.square
                          ? const Color(0xFFFFF0D0)
                          : secondaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _aspectRatio = CardAspectRatio.square);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 1. Color Theme selector pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _themeOption('تراثي بيج', CardThemePreset.classicBeige),
                  _themeOption('ملكي داكن', CardThemePreset.royalDark),
                  _themeOption('خشبي دافئ', CardThemePreset.warmWood),
                  _themeOption('أبيض نقي', CardThemePreset.pureLight),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 2. Modern Photo Backgrounds Row
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.photo_library_rounded,
                        size: 16, color: accentColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'خلفيات روحية مصورة (${_photoBackgrounds.length}):',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: accentColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.grid_view_rounded, size: 16),
                      label: const Text(
                        'المعرض الكامل',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _openBackgroundGallerySheet,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Full Gallery Shortcut Card
                      GestureDetector(
                        onTap: _openBackgroundGallerySheet,
                        child: Container(
                          width: 86,
                          height: 62,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isCoptic
                                  ? [
                                      const Color(0xDD784E12),
                                      const Color(0xDD4A3427),
                                    ]
                                  : [
                                      const Color(0xFFE78132),
                                      const Color(0xFFB85A18),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCoptic
                                  ? CopticColors.brightGold
                                  : const Color(0xFFFFD580),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.auto_awesome_mosaic_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(height: 2),
                              Text(
                                'كل الصور (16)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // All 16 Background Cards
                      ..._photoBackgrounds.map((bg) {
                        final isSelected = _selectedBgImage == bg['id'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedBgImage = bg['id'];
                            });
                          },
                          child: Container(
                            width: 82,
                            height: 62,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : (isDark
                                        ? const Color(0x33FFFFFF)
                                        : const Color(0x33764622)),
                                width: isSelected ? 2.5 : 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: accentColor
                                            .withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    bg['id']!,
                                    fit: BoxFit.cover,
                                  ),
                                  Container(
                                    color: Colors.black.withValues(alpha: 0.25),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2, horizontal: 2),
                                      color:
                                          Colors.black.withValues(alpha: 0.60),
                                      child: Text(
                                        bg['title']!,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      top: 3,
                                      right: 3,
                                      child: Icon(
                                        Icons.check_circle,
                                        color: accentColor,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                // Unified Controls Card: Font Size, Darkness & Blur
                Container(
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: widgetCardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: widgetBorderColor,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                            alpha: isCoptic || isDark ? 0.40 : 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          Icon(Icons.tune_rounded,
                              size: 18, color: accentColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedBgImage != null
                                  ? 'تخصيص الخط ومظهر الخلفية'
                                  : 'تخصيص حجم خط الآية',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                          if (_selectedBgImage != null) ...[
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () =>
                                  setState(() => _selectedBgImage = null),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.redAccent.withValues(alpha: 0.35),
                                    width: 1,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.close_rounded,
                                        size: 13, color: Colors.redAccent),
                                    SizedBox(width: 4),
                                    Text(
                                      'إلغاء الصورة',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 1. Font size slider
                      Row(
                        children: [
                          Icon(Icons.format_size_rounded,
                              size: 18, color: accentColor),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'حجم خط الآية: ${_fontSize.toInt()} pt',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _fontSize,
                        min: 15,
                        max: 32,
                        divisions: 17,
                        activeColor: accentColor,
                        inactiveColor: accentColor.withValues(alpha: 0.2),
                        onChanged: (val) => setState(() => _fontSize = val),
                      ),

                      // 2. Darkness & Blur (when photo background is selected)
                      if (_selectedBgImage != null) ...[
                        Divider(
                          color: widgetBorderColor.withValues(alpha: 0.35),
                          height: 18,
                          thickness: 1,
                        ),

                        // Darkness Control
                        Row(
                          children: [
                            Icon(Icons.brightness_medium_rounded,
                                size: 17, color: accentColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'درجة التعتيم (${(_bgDarkness * 100).toInt()}%):',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: primaryTextColor,
                                ),
                              ),
                            ),
                            _darknessChip('25%', 0.25, accentColor),
                            const SizedBox(width: 3),
                            _darknessChip('45%', 0.45, accentColor),
                            const SizedBox(width: 3),
                            _darknessChip('70%', 0.70, accentColor),
                          ],
                        ),
                        Slider(
                          value: _bgDarkness,
                          min: 0.15,
                          max: 0.85,
                          divisions: 14,
                          activeColor: accentColor,
                          inactiveColor: accentColor.withValues(alpha: 0.2),
                          onChanged: (val) =>
                              setState(() => _bgDarkness = val),
                        ),

                        // Blur Control
                        Row(
                          children: [
                            Icon(Icons.blur_on_rounded,
                                size: 17, color: accentColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'ضبابية وتمويه (Blur): ${_bgBlur == 0 ? "بدون" : "${_bgBlur.toInt()} pt"}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: primaryTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _bgBlur,
                          min: 0.0,
                          max: 6.0,
                          divisions: 6,
                          activeColor: accentColor,
                          inactiveColor: accentColor.withValues(alpha: 0.2),
                          onChanged: (val) => setState(() => _bgBlur = val),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 3. Font Style selector for card verse only
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.font_download_rounded,
                        size: 16, color: accentColor),
                    const SizedBox(width: 6),
                    Text(
                      'نمط خط الآية في الصورة:',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _availableFonts.map((f) {
                      final isSelected = _selectedFontFamily == f['id'];
                      return Padding(
                        padding: const EdgeInsets.only(left: 6.0),
                        child: ChoiceChip(
                          showCheckmark: false,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          label: Text(
                            f['name']!,
                            style: AppData.getSpecificBibleTextStyle(
                              f['id']!,
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? const Color(0xFFFFF0D0)
                                  : secondaryTextColor,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: chipSelectedColor,
                          backgroundColor: widgetCardBg,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedFontFamily = f['id']!);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Card Preview Area
            Center(
              child: RepaintBoundary(
                key: _repaintKey,
                child: _buildCardDesign(),
              ),
            ),

            const SizedBox(height: 24),

            // Save to Gallery Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0x66A5D6A7)),
                ),
                elevation: 4,
              ),
              icon: _isSavingToGallery
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.file_download_rounded, size: 24),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isSavingToGallery
                      ? 'جاري حفظ الصورة في المعرض...'
                      : 'حفظ الصورة في المعرض (ألبوم الصور) 💾',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              onPressed:
                  (_isGenerating || _isSavingToGallery) ? null : _saveToGallery,
            ),
            const SizedBox(height: 12),

            // Share Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xCC6D4C41),
                foregroundColor: const Color(0xFFFFF0D0),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0x66FFF0D0)),
                ),
                elevation: 4,
              ),
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFFFF0D0),
                      ),
                    )
                  : const Icon(Icons.share_rounded, size: 22),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isGenerating
                      ? 'جاري تجهيز الصورة...'
                      : 'مشاركة كصورة (حالة واتساب / ستوري) 📤',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              onPressed:
                  (_isGenerating || _isSavingToGallery) ? null : _shareImage,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}

  Widget _darknessChip(String label, double value, Color accentColor) {
    final isSelected = (_bgDarkness - value).abs() < 0.05;
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    return InkWell(
      onTap: () => setState(() => _bgDarkness = value),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.25)
              : (isCoptic || isDark ? const Color(0x33000000) : Colors.transparent),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? accentColor
                : (isCoptic || isDark
                    ? Colors.white24
                    : Colors.grey.withValues(alpha: 0.3)),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? accentColor
                : (isCoptic
                    ? CopticColors.subGoldText
                    : (isDark ? Colors.white70 : Colors.grey.shade700)),
          ),
        ),
      ),
    );
  }

  Widget _themeOption(String label, CardThemePreset theme) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;
    final isSelected = _selectedTheme == theme && _selectedBgImage == null;
    final widgetCardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xE8F8F0E3));
    final chipSelectedColor =
        isCoptic ? const Color(0xB38C5B23) : const Color(0xCC6D4C41);
    final unselectedTextColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white70 : Colors.brown);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: chipSelectedColor,
        backgroundColor: widgetCardBg,
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFFFFF0D0) : unselectedTextColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedTheme = theme;
              _selectedBgImage = null; // Clear photo background when color theme is chosen
            });
          }
        },
      ),
    );
  }

  Widget _buildCardDesign() {
    final screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = (screenWidth - 48).clamp(260.0, 330.0);
    final double cardHeight = _aspectRatio == CardAspectRatio.story
        ? (cardWidth * 1.42).clamp(370.0, 470.0)
        : cardWidth;

    // Theme Styling variables
    Color bgColor;
    Color textColor;
    Color refColor;
    Color borderColor;
    Color watermarkColor;
    LinearGradient? gradient;

    if (_selectedBgImage != null) {
      // Photo Background configuration
      bgColor = Colors.black;
      textColor = const Color(0xFFFFFBF0);
      refColor = const Color(0xFFFFD180);
      borderColor = const Color(0x77FFD180);
      watermarkColor = const Color(0xDDFFFFFF);
      gradient = null;
    } else {
      switch (_selectedTheme) {
        case CardThemePreset.classicBeige:
          bgColor = const Color(0xFFF7F1E5);
          textColor = const Color(0xFF4A3427);
          refColor = const Color(0xFF8B6A3E);
          borderColor = const Color(0x668B6A3E);
          watermarkColor = const Color(0x998B6A3E);
          gradient = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFDF8), Color(0xFFF4EDE0)],
          );
          break;

        case CardThemePreset.royalDark:
          bgColor = const Color(0xFF1B1E22);
          textColor = const Color(0xFFF6EADB);
          refColor = const Color(0xFFE5A93C);
          borderColor = const Color(0x66E5A93C);
          watermarkColor = const Color(0x99E5A93C);
          gradient = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF24292E), Color(0xFF14171A)],
          );
          break;

        case CardThemePreset.warmWood:
          bgColor = const Color(0xFF4A3427);
          textColor = const Color(0xFFFFF3DB);
          refColor = const Color(0xFFE7B879);
          borderColor = const Color(0x66FFF3DB);
          watermarkColor = const Color(0x88FFF3DB);
          gradient = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5E4233), Color(0xFF332015)],
          );
          break;

        case CardThemePreset.pureLight:
          bgColor = Colors.white;
          textColor = const Color(0xFF2C3E50);
          refColor = const Color(0xFFE67E22);
          borderColor = const Color(0x33000000);
          watermarkColor = const Color(0x66000000);
          gradient = null;
          break;
      }
    }

    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            offset: Offset(0, 8),
            color: Color(0x33000000),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Layer (Gradient or Image with Blur + Darkness)
            if (gradient != null)
              Container(decoration: BoxDecoration(gradient: gradient)),
            if (_selectedBgImage != null) ...[
              if (_bgBlur > 0)
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: _bgBlur,
                    sigmaY: _bgBlur,
                  ),
                  child: Image.asset(
                    _selectedBgImage!,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Image.asset(
                  _selectedBgImage!,
                  fit: BoxFit.cover,
                ),
              // Darkness overlay
              Container(
                color: Colors.black.withValues(alpha: _bgDarkness),
              ),
            ],

            // Content on top
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
          // Top Icon & Decoration
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 1,
                width: 40,
                color: borderColor,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.auto_awesome,
                  size: 20,
                  color: refColor,
                ),
              ),
              Container(
                height: 1,
                width: 40,
                color: borderColor,
              ),
            ],
          ),

          // Central Verse & Reference
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '« ${_textController.text} »',
                      textAlign: TextAlign.center,
                      style: AppData.getSpecificBibleTextStyle(
                        _selectedFontFamily,
                        fontSize: _fontSize,
                        height: 1.6,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ).copyWith(
                        shadows: _selectedBgImage != null
                            ? [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.85),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: refColor.withValues(
                            alpha: _selectedBgImage != null ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: refColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        _refController.text,
                        style: AppData.getSpecificBibleTextStyle(
                          _selectedFontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: refColor,
                        ).copyWith(
                          shadows: _selectedBgImage != null
                              ? [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    blurRadius: 6,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Watermark / App Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu_book_rounded, size: 14, color: watermarkColor),
              const SizedBox(width: 6),
              Text(
                'My Bible 🕊️',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                  color: watermarkColor,
                  shadows: _selectedBgImage != null
                      ? [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.8),
                            blurRadius: 6,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ],
),
),
);
}
}
