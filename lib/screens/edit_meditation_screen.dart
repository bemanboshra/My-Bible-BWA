import 'package:flutter/material.dart';

import '../models/meditation.dart';
import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import 'meditations_screen.dart';

class EditMeditationScreen extends StatefulWidget {
  final Meditation? existingMeditation;
  final String? initialVerse;
  final String? initialReference;
  final String? initialBook;
  final int? initialChapter;
  final String? initialContent;

  const EditMeditationScreen({
    super.key,
    this.existingMeditation,
    this.initialVerse,
    this.initialReference,
    this.initialBook,
    this.initialChapter,
    this.initialContent,
  });

  @override
  State<EditMeditationScreen> createState() => _EditMeditationScreenState();
}

class _EditMeditationScreenState extends State<EditMeditationScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _verseController;
  late final TextEditingController _refController;
  late final TextEditingController _contentController;
  late final TextEditingController _prayerController;

  late String _selectedCategory;
  bool _isEditingVerse = false;

  final List<String> _categories = [
    'سلام واطمئنان',
    'شكر وتسبيح',
    'رجاء وقوة',
    'توبة وغفران',
    'إرشاد وحكمة',
    'محبة وعطاء',
    'عام',
  ];

  @override
  void initState() {
    super.initState();

    final exist = widget.existingMeditation;
    final defaultRef = exist?.verseReference ??
        widget.initialReference ??
        (widget.initialBook != null && widget.initialChapter != null
            ? '${widget.initialBook} ${widget.initialChapter}'
            : '');

    final defaultVerse = exist?.verse ?? widget.initialVerse ?? '';

    final defaultTitle = exist?.title ??
        (defaultRef.isNotEmpty ? 'تأمل في $defaultRef' : 'تأمل روحي');

    _titleController = TextEditingController(text: defaultTitle);
    _verseController = TextEditingController(text: defaultVerse);
    _refController = TextEditingController(text: defaultRef);
    _contentController =
        TextEditingController(text: exist?.content ?? widget.initialContent ?? '');
    _prayerController = TextEditingController(text: exist?.prayer ?? '');

    _selectedCategory = exist?.category ?? 'سلام واطمئنان';
    if (!_categories.contains(_selectedCategory)) {
      _categories.insert(0, _selectedCategory);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _verseController.dispose();
    _refController.dispose();
    _contentController.dispose();
    _prayerController.dispose();
    super.dispose();
  }

  Future<void> _saveMeditation() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك اكتب تأملك الروحي أولاً'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final exist = widget.existingMeditation;
    final id = exist?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final title = _titleController.text.trim().isEmpty
        ? 'تأمل روحي'
        : _titleController.text.trim();
    final verse = _verseController.text.trim();
    final ref = _refController.text.trim();
    final prayer = _prayerController.text.trim();

    final med = Meditation(
      id: id,
      title: title,
      verse: verse,
      verseReference: ref,
      bookName: exist?.bookName ?? widget.initialBook ?? '',
      chapterNumber: exist?.chapterNumber ?? widget.initialChapter ?? 1,
      content: content,
      prayer: prayer,
      category: _selectedCategory,
      createdAt: exist?.createdAt ?? DateTime.now(),
      isUserCreated: true,
    );

    await AppData.saveUserMeditation(med);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(exist != null
            ? 'تم حفظ التعديلات بنجاح ✨'
            : 'تم حفظ التأمل في دفتر تأملاتك بنجاح 🕊️'),
        backgroundColor: const Color(0xFF5D7C68),
      ),
    );

    // If opened from reading or another screen, replace with MeditationsScreen
    // so the user immediately sees their meditation card
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MeditationsScreen(initialTab: 0),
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

    final isEditing = widget.existingMeditation != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? Colors.transparent
              : (isDark ? const Color(0xFF171A1F) : const Color(0xFFF4EBDD)),
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(isEditing ? 'تعديل التأمل ✏️' : 'كتابة تأمل روحي ✍️'),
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
            TextButton.icon(
              icon: const Icon(Icons.check, color: Color(0xFFFFF0D0)),
              label: const Text(
                'حفظ',
                style: TextStyle(
                  color: Color(0xFFFFF0D0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: _saveMeditation,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================
              // VERSE CARD (الآية المحددة)
              // ==========================================
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x15000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.format_quote_rounded,
                            color: accentColor, size: 22),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'الآية المختارة للتأمل',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _isEditingVerse
                                ? Icons.check_circle_outline
                                : Icons.edit_note,
                            size: 20,
                            color: textColor.withValues(alpha: 0.7),
                          ),
                          tooltip: _isEditingVerse
                              ? 'تم تعديل الآية'
                              : 'تعديل نص الآية أو الشاهد',
                          onPressed: () {
                            setState(() => _isEditingVerse = !_isEditingVerse);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (_isEditingVerse) ...[
                      TextField(
                        controller: _verseController,
                        maxLines: null,
                        decoration: InputDecoration(
                          labelText: 'نص الآية',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _refController,
                        decoration: InputDecoration(
                          labelText: 'الشاهد (مثال: يوحنا 3 : 16)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        '«${_verseController.text}»',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _refController.text,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ==========================================
              // TITLE INPUT
              // ==========================================
              Text(
                'عنوان التأمل:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'اكتب عنواناً مختصراً لتأملك...',
                  hintStyle: TextStyle(color: textColor.withValues(alpha: 0.4)),
                  filled: true,
                  fillColor: cardBg,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: accentColor, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==========================================
              // CATEGORY CHIPS
              // ==========================================
              Text(
                'التصنيف / الموضوع:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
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

              const SizedBox(height: 18),

              // ==========================================
              // USER'S PERSONAL REFLECTION (MAIN FIELD)
              // ==========================================
              Row(
                children: [
                  Icon(Icons.edit, color: accentColor, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'تأملك الشخصي (اكتب بيدك ما لمسك الله به):',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _contentController,
                minLines: 7,
                maxLines: null,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.7,
                  color: textColor,
                ),
                decoration: InputDecoration(
                  hintText:
                      'اكتب تأملك الشخصي هنا...\n• ما المعنى الذي تكلّم به الله لقلبك في هذه الآية؟\n• كيف ينطبق على ظروفك أو حياتك اليوم؟\n• ما القرار الذي اتخذته؟',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: textColor.withValues(alpha: 0.45),
                  ),
                  filled: true,
                  fillColor: cardBg,
                  contentPadding: const EdgeInsets.all(16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: accentColor, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ==========================================
              // PERSONAL PRAYER FIELD (OPTIONAL)
              // ==========================================
              Row(
                children: [
                  const Icon(Icons.spa_outlined, color: Colors.teal, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'صلاة أو طلبة من قلبك (اختياري):',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _prayerController,
                minLines: 3,
                maxLines: null,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: textColor,
                ),
                decoration: InputDecoration(
                  hintText:
                      'يارب، أعطني أن أعيش هذه الآية في يومي، واحمِ قلبي من كل قلق...',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: textColor.withValues(alpha: 0.4),
                  ),
                  filled: true,
                  fillColor: cardBg,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ==========================================
              // SAVE BUTTON
              // ==========================================
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xCC6D4C41),
                    foregroundColor: const Color(0xFFFFF0D0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.save_rounded, size: 22),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isEditing ? 'حفظ التعديلات 💾' : 'حفظ التأمل في دفتري 💾',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onPressed: _saveMeditation,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ),
  );
}
}

