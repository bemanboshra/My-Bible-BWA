import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/bible_books.dart';
import '../data/canonical_books.dart';
import '../data/reading_plans_data.dart';
import '../models/bible_book.dart';
import '../services/app_data.dart';
import 'coptic_glass.dart';

/// User configuration returned from [CreateReadingPlanSheet].
class CustomPlanRequest {
  final String title;
  final List<BibleBook> selectedBooks;
  final int totalDays;

  const CustomPlanRequest({
    required this.title,
    required this.selectedBooks,
    required this.totalDays,
  });
}

enum _BookFilter { all, newTestament, oldTestament, canonical }

/// Modal bottom sheet allowing the user to pick Bible books and a day count
/// to build a custom reading plan.
class CreateReadingPlanSheet extends StatefulWidget {
  const CreateReadingPlanSheet({super.key});

  @override
  State<CreateReadingPlanSheet> createState() => _CreateReadingPlanSheetState();
}

class _CreateReadingPlanSheetState extends State<CreateReadingPlanSheet> {
  static final List<BibleBook> _allBooks = [
    ...oldTestamentBooks,
    ...newTestamentBooks,
    ...canonicalBooks,
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _daysController =
      TextEditingController(text: '30');
  final ScrollController _booksScrollController = ScrollController();

  final Set<String> _selectedBookNames = <String>{};
  _BookFilter _activeFilter = _BookFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    _daysController.dispose();
    _booksScrollController.dispose();
    super.dispose();
  }

  List<BibleBook> get _selectedBooks =>
      _allBooks.where((b) => _selectedBookNames.contains(b.name)).toList();

  List<BibleBook> get _filteredBooks {
    final base = switch (_activeFilter) {
      _BookFilter.all => _allBooks,
      _BookFilter.newTestament => newTestamentBooks,
      _BookFilter.oldTestament => oldTestamentBooks,
      _BookFilter.canonical => canonicalBooks,
    };
    final query = _searchQuery.trim();
    if (query.isEmpty) return base;
    return base.where((b) => b.name.contains(query)).toList();
  }

  int? get _parsedDays => int.tryParse(_daysController.text.trim());

  void _setDays(int days) {
    final clamped = days < 1 ? 1 : days;
    _daysController.text = '$clamped';
    _daysController.selection = TextSelection.fromPosition(
      TextPosition(offset: _daysController.text.length),
    );
    setState(() {});
  }

  void _toggleVisibleBooks(List<BibleBook> visible) {
    if (visible.isEmpty) return;
    final allSelected =
        visible.every((b) => _selectedBookNames.contains(b.name));
    setState(() {
      if (allSelected) {
        for (final b in visible) {
          _selectedBookNames.remove(b.name);
        }
      } else {
        for (final b in visible) {
          _selectedBookNames.add(b.name);
        }
      }
    });
  }

  void _submit() {
    final selected = _selectedBooks;
    final totalChapters = ReadingPlansData.countChaptersForBooks(selected);
    final days = _parsedDays;
    if (selected.isEmpty ||
        totalChapters == 0 ||
        days == null ||
        days < 1 ||
        days > totalChapters) {
      return;
    }

    Navigator.pop(
      context,
      CustomPlanRequest(
        title: _titleController.text.trim(),
        selectedBooks: selected,
        totalDays: days,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
    final subTextColor = isCoptic
        ? CopticColors.subGoldText
        : textColor.withValues(alpha: 0.72);
    final accentColor =
        isCoptic ? CopticColors.brightGold : const Color(0xFFE78132);
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));
    final errorColor =
        isDark || isCoptic ? const Color(0xFFFF8A80) : const Color(0xFFC62828);

    final selected = _selectedBooks;
    final totalChapters = ReadingPlansData.countChaptersForBooks(selected);
    final filtered = _filteredBooks;
    final days = _parsedDays;

    final bool exceedsMaxDays =
        totalChapters > 0 && days != null && days > totalChapters;
    final bool missingDays = days == null || days < 1;
    final bool canCreate = selected.isNotEmpty &&
        totalChapters > 0 &&
        !missingDays &&
        !exceedsMaxDays;

    final allVisibleSelected = filtered.isNotEmpty &&
        filtered.every((b) => _selectedBookNames.contains(b.name));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.90,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top handle
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                // Header Row
                Row(
                  children: [
                    Icon(Icons.playlist_add_rounded,
                        color: accentColor, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تشكيل خطة قراءة مخصصة',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: textColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Divider(
                  height: 10,
                  color: borderColor.withValues(alpha: 0.35),
                ),

                // Scrollable Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 6, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Optional Custom Title
                        TextField(
                          controller: _titleController,
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: _inputDecoration(
                            label: 'اسم الخطة (اختياري)',
                            hint: 'مثلاً: الأناجيل والمزامير في شهر',
                            icon: Icons.edit_note_rounded,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            accentColor: accentColor,
                            borderColor: borderColor,
                            fillColor: cardSurface,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 2. Book Selection Header & Live Counters
                        Row(
                          children: [
                            Icon(Icons.menu_book_rounded,
                                size: 18, color: accentColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'اختر الأسفار:',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                '${selected.length} سفر • $totalChapters أصحاح',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isCoptic
                                      ? CopticColors.brightGold
                                      : textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Category Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _filterChip(
                                label: 'الكل (${_allBooks.length})',
                                filter: _BookFilter.all,
                                accentColor: accentColor,
                                textColor: textColor,
                                borderColor: borderColor,
                                surface: cardSurface,
                              ),
                              const SizedBox(width: 6),
                              _filterChip(
                                label:
                                    'العهد الجديد (${newTestamentBooks.length})',
                                filter: _BookFilter.newTestament,
                                accentColor: accentColor,
                                textColor: textColor,
                                borderColor: borderColor,
                                surface: cardSurface,
                              ),
                              const SizedBox(width: 6),
                              _filterChip(
                                label:
                                    'العهد القديم (${oldTestamentBooks.length})',
                                filter: _BookFilter.oldTestament,
                                accentColor: accentColor,
                                textColor: textColor,
                                borderColor: borderColor,
                                surface: cardSurface,
                              ),
                              const SizedBox(width: 6),
                              _filterChip(
                                label:
                                    'القانونية (${canonicalBooks.length})',
                                filter: _BookFilter.canonical,
                                accentColor: accentColor,
                                textColor: textColor,
                                borderColor: borderColor,
                                surface: cardSurface,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Book Search Field
                        TextField(
                          controller: _searchController,
                          style: TextStyle(color: textColor, fontSize: 13),
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          decoration: _inputDecoration(
                            hint: 'ابحث عن سفر...',
                            icon: Icons.search_rounded,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            accentColor: accentColor,
                            borderColor: borderColor,
                            fillColor: cardSurface,
                            dense: true,
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear,
                                        size: 18, color: subTextColor),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Quick Bulk Selection Bar
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                '${filtered.length} سفر معروض',
                                style: TextStyle(
                                    fontSize: 11.5, color: subTextColor),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: filtered.isEmpty
                                        ? null
                                        : () => _toggleVisibleBooks(filtered),
                                    style: TextButton.styleFrom(
                                      foregroundColor: accentColor,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      allVisibleSelected
                                          ? 'إلغاء المعروض'
                                          : 'تحديد المعروض',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (_selectedBookNames.isNotEmpty) ...[
                                    const SizedBox(width: 4),
                                    TextButton(
                                      onPressed: () => setState(
                                          () => _selectedBookNames.clear()),
                                      style: TextButton.styleFrom(
                                        foregroundColor: errorColor,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'مسح الكل',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Scrollable 2-Column Book Grid
                        Container(
                          height: 175,
                          decoration: BoxDecoration(
                            color: cardSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: borderColor.withValues(alpha: 0.6),
                            ),
                          ),
                          child: filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    'لا يوجد سفر بهذا الاسم',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: subTextColor,
                                    ),
                                  ),
                                )
                              : RawScrollbar(
                                  controller: _booksScrollController,
                                  thumbVisibility: true,
                                  interactive: true,
                                  thickness: 4,
                                  radius: const Radius.circular(8),
                                  thumbColor:
                                      accentColor.withValues(alpha: 0.6),
                                  child: GridView.builder(
                                    controller: _booksScrollController,
                                    padding: const EdgeInsets.all(8),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                      childAspectRatio: 3.15,
                                    ),
                                    itemCount: filtered.length,
                                    itemBuilder: (context, index) {
                                      final book = filtered[index];
                                      final isSelected = _selectedBookNames
                                          .contains(book.name);
                                      final chaptersCount =
                                          book.availableChapters.length;

                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedBookNames
                                                  .remove(book.name);
                                            } else {
                                              _selectedBookNames.add(book.name);
                                            }
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? accentColor.withValues(
                                                    alpha: 0.18)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: isSelected
                                                  ? accentColor
                                                  : borderColor.withValues(
                                                      alpha: 0.45),
                                              width: isSelected ? 1.4 : 1.0,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                isSelected
                                                    ? Icons.check_circle_rounded
                                                    : Icons
                                                        .radio_button_unchecked_rounded,
                                                size: 16,
                                                color: isSelected
                                                    ? accentColor
                                                    : subTextColor.withValues(
                                                        alpha: 0.55),
                                              ),
                                              const SizedBox(width: 5),
                                              Expanded(
                                                child: Text(
                                                  book.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.w500,
                                                    color: textColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '$chaptersCount',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected
                                                      ? accentColor
                                                      : subTextColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ),
                        const SizedBox(height: 14),

                        // 3. Days Input & Average Display
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.calendar_today_rounded,
                                      size: 17, color: accentColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    'عدد الأيام:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                              if (canCreate)
                                Text(
                                  'المعدل: ~${(totalChapters / days).toStringAsFixed(1)} أصحاح/يوم',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: accentColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            _stepButton(
                              icon: Icons.remove_rounded,
                              onTap: () => _setDays((days ?? 1) - 1),
                              surface: cardSurface,
                              borderColor: borderColor,
                              iconColor: textColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _daysController,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                onChanged: (_) => setState(() {}),
                                decoration: _inputDecoration(
                                  hint: 'عدد الأيام',
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  accentColor:
                                      exceedsMaxDays ? errorColor : accentColor,
                                  borderColor:
                                      exceedsMaxDays ? errorColor : borderColor,
                                  fillColor: cardSurface,
                                  dense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _stepButton(
                              icon: Icons.add_rounded,
                              onTap: () {
                                final next = (days ?? 0) + 1;
                                if (totalChapters > 0 && next > totalChapters) {
                                  _setDays(totalChapters);
                                } else {
                                  _setDays(next);
                                }
                              },
                              surface: cardSurface,
                              borderColor: borderColor,
                              iconColor: textColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Quick Days Presets
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [7, 14, 30, 60, 90, 180, 365].map((preset) {
                              final isActive = days == preset;
                              final isOverLimit =
                                  totalChapters > 0 && preset > totalChapters;
                              return Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: ChoiceChip(
                                  label: Text('$preset يوم'),
                                  selected: isActive,
                                  onSelected: (_) => _setDays(preset),
                                  labelStyle: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: isActive
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isActive
                                        ? (isCoptic
                                            ? const Color(0xFF1A1008)
                                            : Colors.white)
                                        : (isOverLimit
                                            ? subTextColor.withValues(
                                                alpha: 0.5)
                                            : textColor),
                                  ),
                                  selectedColor: accentColor,
                                  backgroundColor: cardSurface,
                                  side: BorderSide(
                                    color: isActive
                                        ? accentColor
                                        : borderColor.withValues(alpha: 0.45),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Pinned Validation / Max-Days Alert Banner
                if (exceedsMaxDays) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: errorColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: errorColor.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: errorColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'الحد الأقصى لعدد الأيام هو عدد الأصحاحات المختارة ($totalChapters يوم) عشان كل يوم يكون فيه قراءة.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: errorColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => _setDays(totalChapters),
                          style: TextButton.styleFrom(
                            foregroundColor: errorColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'ضبط ($totalChapters)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (selected.isEmpty) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اختر سفراً واحداً على الأقل من القائمة لبدء تشكيل الخطة.',
                      style: TextStyle(fontSize: 12, color: subTextColor),
                    ),
                  ),
                ] else if (missingDays) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'أدخل عدد أيام صحيحاً (من 1 إلى $totalChapters يوم).',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: errorColor,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // Create Plan Primary Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: canCreate ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor:
                          isCoptic ? const Color(0xFF1A1008) : Colors.white,
                      disabledBackgroundColor:
                          borderColor.withValues(alpha: 0.25),
                      disabledForegroundColor:
                          subTextColor.withValues(alpha: 0.6),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        canCreate
                            ? 'إعداد الخطة ($totalChapters أصحاحاً على $days يوم)'
                            : 'إعداد الخطة',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required _BookFilter filter,
    required Color accentColor,
    required Color textColor,
    required Color borderColor,
    required Color surface,
  }) {
    final isSelected = _activeFilter == filter;
    final isCoptic = AppData.copticTheme;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _activeFilter = filter),
      selectedColor: accentColor,
      backgroundColor: surface,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected
            ? (isCoptic ? const Color(0xFF1A1008) : Colors.white)
            : textColor,
      ),
      side: BorderSide(
        color: isSelected ? accentColor : borderColor.withValues(alpha: 0.5),
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _stepButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color surface,
    required Color borderColor,
    required Color iconColor,
  }) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor.withValues(alpha: 0.7)),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? label,
    required String hint,
    IconData? icon,
    required Color textColor,
    required Color subTextColor,
    required Color accentColor,
    required Color borderColor,
    required Color fillColor,
    bool dense = false,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: subTextColor, fontSize: 13),
      hintText: hint,
      hintStyle: TextStyle(color: subTextColor.withValues(alpha: 0.65), fontSize: 13),
      prefixIcon: icon != null ? Icon(icon, color: accentColor, size: 20) : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor,
      isDense: dense,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: dense ? 10 : 12,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor.withValues(alpha: 0.55)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accentColor, width: 1.5),
      ),
    );
  }
}

