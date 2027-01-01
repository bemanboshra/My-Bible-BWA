import 'package:flutter/material.dart';

import '../models/pharmacy_category.dart';
import '../screens/bible_pharmacy_screen.dart';
import '../services/app_data.dart';
import 'coptic_glass.dart';
import 'home_widgets.dart';

/// Shows an ultra-smooth, 120Hz-optimized bottom sheet to add any verse to the Bible Pharmacy.
Future<void> showAddToPharmacySheet(
  BuildContext context, {
  required String verseText,
  required String reference,
  String? bookName,
  int? chapterNumber,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    useSafeArea: true,
    builder: (ctx) => _AddToPharmacySheetContent(
      verseText: verseText,
      reference: reference,
      bookName: bookName,
      chapterNumber: chapterNumber,
    ),
  );
}

class _AddToPharmacySheetContent extends StatefulWidget {
  final String verseText;
  final String reference;
  final String? bookName;
  final int? chapterNumber;

  const _AddToPharmacySheetContent({
    required this.verseText,
    required this.reference,
    this.bookName,
    this.chapterNumber,
  });

  @override
  State<_AddToPharmacySheetContent> createState() =>
      _AddToPharmacySheetContentState();
}

class _AddToPharmacySheetContentState
    extends State<_AddToPharmacySheetContent> {
  late String _selectedCatId;
  late final TextEditingController _noteController;
  late final TextEditingController _newFeelingTitleController;
  late final TextEditingController _newFeelingEmojiController;

  bool _isAddingInlineFeeling = false;
  late List<PharmacyCategory> _categories;

  @override
  void initState() {
    super.initState();
    _categories = AppData.getAllPharmacyCategories();
    _selectedCatId = _categories.isNotEmpty ? _categories.first.id : 'peace';
    _noteController = TextEditingController();
    _newFeelingTitleController = TextEditingController();
    _newFeelingEmojiController = TextEditingController(text: '🕊️');
  }

  @override
  void dispose() {
    _noteController.dispose();
    _newFeelingTitleController.dispose();
    _newFeelingEmojiController.dispose();
    super.dispose();
  }

  Future<void> _saveInlineFeeling() async {
    final title = _newFeelingTitleController.text.trim();
    var emoji = _newFeelingEmojiController.text.trim();
    if (emoji.isEmpty) emoji = '🕊️';

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('برجاء كتابة اسم الشعور أولاً'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final newCat = await AppData.addCustomPharmacyCategory(
      title: title,
      emoji: emoji,
    );

    if (!mounted) return;

    setState(() {
      _categories = AppData.getAllPharmacyCategories();
      _selectedCatId = newCat.id;
      _isAddingInlineFeeling = false;
      _newFeelingTitleController.clear();
      _newFeelingEmojiController.text = '🕊️';
    });

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppData.darkMode;
    final isCoptic = AppData.copticTheme;

    final bg = isCoptic
        ? const Color(0xFA140D07)
        : (isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA));
    final sheetTextColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427));
    final accentColor = isCoptic
        ? CopticColors.brightGold
        : const Color(0xFFE78132);
    final borderColor = isCoptic
        ? const Color(0x88E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RepaintBoundary(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.88,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(
                color: borderColor,
                width: isCoptic ? 1.4 : 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 18,
                  color: Color(0x33000000),
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetTextColor.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: VectorCrossIcon(size: 20, color: accentColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إضافة الآية إلى صيدلية الآيات',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: sheetTextColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.reference,
                              style: TextStyle(
                                fontSize: 12,
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        color: sheetTextColor.withValues(alpha: 0.6),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Verse quote card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCoptic
                          ? const Color(0x33000000)
                          : (isDark
                                ? const Color(0x33000000)
                                : const Color(0x1F8B6A3E)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: accentColor.withValues(
                          alpha: isCoptic ? 0.45 : 0.3,
                        ),
                      ),
                    ),
                    child: Text(
                      '« ${widget.verseText} »',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category Selection Heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'بماذا تشعر؟ اختر تصنيف الشعور:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: sheetTextColor,
                        ),
                      ),
                      if (!_isAddingInlineFeeling)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isAddingInlineFeeling = true;
                            });
                          },
                          child: Text(
                            '+ إضافة شعور جديد',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ..._categories.map((cat) {
                        final isSelected = _selectedCatId == cat.id;
                        return InkWell(
                          onTap: () {
                            setState(() => _selectedCatId = cat.id);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? accentColor
                                  : (isCoptic
                                        ? const Color(0x332E1F14)
                                        : (isDark
                                              ? const Color(0xFF333A42)
                                              : const Color(0xFFF1E6D4))),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : (isCoptic
                                          ? const Color(0x66E5B56A)
                                          : (isDark
                                                ? const Color(0x445D8B87)
                                                : const Color(0x558B6A3E))),
                                width: isSelected ? 1.6 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  cat.emoji,
                                  style: const TextStyle(fontSize: 15),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.title,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? (isCoptic
                                              ? const Color(0xFF140E0A)
                                              : Colors.white)
                                        : sheetTextColor,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.check,
                                    size: 14,
                                    color: isCoptic
                                        ? const Color(0xFF140E0A)
                                        : Colors.white,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),

                      // Inline toggle button if not expanded
                      if (!_isAddingInlineFeeling)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isAddingInlineFeeling = true;
                            });
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isCoptic
                                  ? const Color(0x28E5B56A)
                                  : (isDark
                                        ? const Color(0x285D8B87)
                                        : const Color(0x288B6A3E)),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isCoptic
                                    ? CopticColors.brightGold.withValues(
                                        alpha: 0.6,
                                      )
                                    : accentColor.withValues(alpha: 0.6),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accentColor,
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 14,
                                    color: isCoptic
                                        ? const Color(0xFF140E0A)
                                        : Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'شعور جديد',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: isCoptic
                                        ? CopticColors.brightGold
                                        : accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  // INLINE FEELING CREATOR (Zero-lag, replaces stacked bottom sheets!)
                  if (_isAddingInlineFeeling) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCoptic
                            ? const Color(0x4426180E)
                            : (isDark
                                  ? const Color(0xFF2B333B)
                                  : const Color(0xFFF3E9DA)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.6),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'إضافة شعور جديد سريعاً 🌿',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isAddingInlineFeeling = false;
                                  });
                                },
                                child: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: sheetTextColor.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 75,
                                child: TextField(
                                  controller: _newFeelingEmojiController,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 22),
                                  maxLength: 4,
                                  keyboardAppearance: isDark
                                      ? Brightness.dark
                                      : Brightness.light,
                                  decoration: InputDecoration(
                                    labelText: 'إيموجي',
                                    labelStyle: TextStyle(
                                      fontSize: 11,
                                      color: sheetTextColor.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                    counterText: '',
                                    filled: true,
                                    fillColor: isCoptic
                                        ? const Color(0x33000000)
                                        : (isDark
                                              ? const Color(0x22FFFFFF)
                                              : const Color(0x118B6A3E)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: borderColor.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _newFeelingTitleController,
                                  cursorColor: accentColor,
                                  keyboardAppearance: isDark
                                      ? Brightness.dark
                                      : Brightness.light,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: sheetTextColor,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'اسم الشعور',
                                    hintText: 'مثال: رجاء، طمأنينة...',
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      color: sheetTextColor.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: isCoptic
                                        ? const Color(0x33000000)
                                        : (isDark
                                              ? const Color(0x22FFFFFF)
                                              : const Color(0x118B6A3E)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: borderColor.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 40,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: isCoptic
                                    ? const Color(0xFF140E0A)
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text(
                                'حفظ واختيار الشعور',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: _saveInlineFeeling,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Note / Reflection input
                  Text(
                    'روشتة وتأمل الآية (اكتب ما لمس قلبك):',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: sheetTextColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: isCoptic
                          ? const Color(0x33000000)
                          : (isDark ? const Color(0xFF1B1E22) : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: 1.2),
                    ),
                    child: TextField(
                      controller: _noteController,
                      maxLines: 3,
                      cursorColor: accentColor,
                      keyboardAppearance: isDark
                          ? Brightness.dark
                          : Brightness.light,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: sheetTextColor,
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.all(12),
                        hintText:
                            'اكتب تأملك أو كيف تعزيك هذه الآية في هذا الشعور...',
                        hintStyle: TextStyle(
                          fontSize: 12.5,
                          color: isCoptic
                              ? CopticColors.subGoldText.withValues(alpha: 0.5)
                              : (isDark
                                    ? Colors.white38
                                    : const Color(0x88764622)),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: isCoptic
                            ? const Color(0xFF140E0A)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 20),
                      label: const Text(
                        'حفظ في الصيدلية وفتح الشعور 🌿',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () async {
                        final note = _noteController.text.trim().isNotEmpty
                            ? _noteController.text.trim()
                            : 'آية تعزية مباركة لمست قلبي في وقت الاحتياج.';

                        final newVerse = PharmacyVerse(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          verse: widget.verseText,
                          reference: widget.reference,
                          bookName: widget.bookName ?? '',
                          chapterNumber: widget.chapterNumber ?? 0,
                          reflectionNote: note,
                          isUserAdded: true,
                          categoryId: _selectedCatId,
                        );

                        // Save non-blockingly
                        await AppData.addUserPharmacyVerse(newVerse);

                        if (!context.mounted) return;

                        // Unfocus keyboard first
                        FocusScope.of(context).unfocus();

                        final targetCatId = _selectedCatId;

                        // Pop bottom sheet cleanly
                        Navigator.pop(context);

                        // Allow slide-out animation to finish cleanly before pushing new screen
                        Future.delayed(const Duration(milliseconds: 120), () {
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BiblePharmacyScreen(
                                  initialCategoryId: targetCatId,
                                ),
                              ),
                            );
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
