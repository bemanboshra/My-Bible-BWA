import 'package:flutter/material.dart';
import '../models/pharmacy_category.dart';
import '../services/app_data.dart';
import 'coptic_glass.dart';

/// Shows an ultra-fast, 120Hz-optimized modal bottom sheet to add a new feeling category.
Future<PharmacyCategory?> showAddFeelingSheet(
  BuildContext context, {
  bool? isDark,
  bool? isCoptic,
}) async {
  return showModalBottomSheet<PharmacyCategory>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    useSafeArea: true,
    builder: (ctx) => _AddFeelingSheetContent(
      isDark: isDark ?? AppData.darkMode,
      isCoptic: isCoptic ?? AppData.copticTheme,
    ),
  );
}

class _AddFeelingSheetContent extends StatefulWidget {
  final bool isDark;
  final bool isCoptic;

  const _AddFeelingSheetContent({
    required this.isDark,
    required this.isCoptic,
  });

  @override
  State<_AddFeelingSheetContent> createState() =>
      _AddFeelingSheetContentState();
}

class _AddFeelingSheetContentState extends State<_AddFeelingSheetContent> {
  late final TextEditingController _titleController;
  late final TextEditingController _emojiController;
  late final FocusNode _titleFocusNode;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _emojiController = TextEditingController(text: '🕊️');
    _titleFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _emojiController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    var emoji = _emojiController.text.trim();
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

    FocusScope.of(context).unfocus();

    final newCat = await AppData.addCustomPharmacyCategory(
      title: title,
      emoji: emoji,
    );

    if (!mounted) return;

    Navigator.pop(context, newCat);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة شعور "$title" $emoji بنجاح 🌿'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = widget.isCoptic;
    final isDark = widget.isDark;

    final cardBg = isCoptic
        ? const Color(0xFA140E0A)
        : (isDark ? const Color(0xFF1E2328) : const Color(0xFFFAF6EE));

    final borderColor = isCoptic
        ? const Color(0x88E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));

    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFECEFF1) : const Color(0xFF3E2723));

    final accentColor =
        isCoptic ? CopticColors.brightGold : const Color(0xFFE78132);

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RepaintBoundary(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: textColor.withValues(alpha: 0.25),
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
                        child: Icon(
                          Icons.add_reaction_outlined,
                          color: accentColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'إضافة شعور جديد للصيدلية',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اكتب الإيموجي المناسب واسم الشعور ليظهر في صيدلية الآيات:',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Inputs Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _emojiController,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24),
                          maxLength: 4,
                          keyboardAppearance:
                              isDark ? Brightness.dark : Brightness.light,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            _titleFocusNode.requestFocus();
                          },
                          decoration: InputDecoration(
                            labelText: 'إيموجي',
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: textColor.withValues(alpha: 0.7),
                            ),
                            hintText: '🕊️',
                            counterText: '',
                            filled: true,
                            fillColor: isCoptic
                                ? const Color(0x33000000)
                                : (isDark
                                    ? const Color(0x22FFFFFF)
                                    : const Color(0x118B6A3E)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: borderColor.withValues(alpha: 0.5),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: accentColor,
                                width: 1.5,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _titleController,
                          focusNode: _titleFocusNode,
                          cursorColor: accentColor,
                          keyboardAppearance:
                              isDark ? Brightness.dark : Brightness.light,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            labelText: 'اسم الشعور',
                            hintText: 'مثال: رجاء، طمأنينة، فرح...',
                            labelStyle: TextStyle(
                              fontSize: 13,
                              color: textColor.withValues(alpha: 0.6),
                            ),
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: textColor.withValues(alpha: 0.35),
                            ),
                            filled: true,
                            fillColor: isCoptic
                                ? const Color(0x33000000)
                                : (isDark
                                    ? const Color(0x22FFFFFF)
                                    : const Color(0x118B6A3E)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: borderColor.withValues(alpha: 0.5),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: accentColor,
                                width: 1.5,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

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
                      icon: const Icon(Icons.add_task_rounded, size: 20),
                      label: const Text(
                        'حفظ الشعور في الصيدلية 🌿',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _submit,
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
