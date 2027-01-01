import 'package:flutter/material.dart';

import '../models/commentary_models.dart';
import '../services/app_data.dart';
import '../services/commentary_service.dart';
import 'coptic_glass.dart';

/// Displays the curated offline Book Introduction card:
/// Author, Date & Context, Purpose, Key Verse, and Quick Outline.
class BookIntroCard extends StatefulWidget {
  final String bookName;
  final bool initiallyExpanded;
  final bool collapsible;
  final VoidCallback? onReadFullIntro;

  const BookIntroCard({
    super.key,
    required this.bookName,
    this.initiallyExpanded = true,
    this.collapsible = false,
    this.onReadFullIntro,
  });

  @override
  State<BookIntroCard> createState() => _BookIntroCardState();
}

class _BookIntroCardState extends State<BookIntroCard> {
  BookIntro? _intro;
  bool _loading = true;
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    final cached = CommentaryService.getCachedBookIntro(widget.bookName);
    if (cached != null) {
      _intro = cached;
      _loading = false;
    } else {
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant BookIntroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookName != widget.bookName) {
      _load();
    }
  }

  Future<void> _load() async {
    final intro = await CommentaryService.getBookIntro(widget.bookName);
    if (!mounted) return;
    setState(() {
      _intro = intro;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox.shrink();
    }
    final intro = _intro;
    if (intro == null) {
      return const SizedBox.shrink();
    }

    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final cardBg = isCoptic
        ? const Color(0xD6140D07)
        : (isDark ? const Color(0xFF23292E) : const Color(0xFFFBF5EA));
    final borderColor = isCoptic
        ? const Color(0x88E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x558B6A3E));
    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF3E2723));
    final subColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white70 : const Color(0xFF6E5E4E));

    return RepaintBoundary(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 1.15),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1E000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              InkWell(
                onTap: widget.collapsible
                    ? () => setState(() => _expanded = !_expanded)
                    : null,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 20,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مقدمة سفر ${widget.bookName}',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                            if (!_expanded) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${intro.author} • ${intro.date}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: subColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.collapsible)
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: accentColor,
                        ),
                    ],
                  ),
                ),
              ),

              if (_expanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Divider(
                        height: 1,
                        color: borderColor.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        icon: Icons.person_outline_rounded,
                        label: 'الكاتب',
                        value: intro.author,
                        accentColor: accentColor,
                        textColor: textColor,
                        subColor: subColor,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        icon: Icons.history_edu_rounded,
                        label: 'تاريخ ومكان الكتابة',
                        value: intro.date,
                        accentColor: accentColor,
                        textColor: textColor,
                        subColor: subColor,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'الهدف من السفر',
                        value: intro.purpose,
                        accentColor: accentColor,
                        textColor: textColor,
                        subColor: subColor,
                      ),
                      if (intro.keyVerse.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 15,
                                    color: accentColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'الآية المحورية للسفر',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '« ${intro.keyVerse} »',
                                style: AppData.getBibleTextStyle(
                                  fontSize: 15,
                                  height: 1.6,
                                  color: textColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (intro.keyVerseRef.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    intro.keyVerseRef,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: subColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (intro.outline.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.account_tree_outlined,
                              size: 16,
                              color: accentColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'التقسيمة السريعة للسفر',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...intro.outline.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.range,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (widget.onReadFullIntro != null) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: widget.onReadFullIntro,
                            icon: const Icon(Icons.menu_book_outlined, size: 17),
                            label: const Text('قراءة المقدمة التفصيلية بالآبائي'),
                            style: TextButton.styleFrom(
                              foregroundColor: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    required Color textColor,
    required Color subColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: accentColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            textDirection: TextDirection.rtl,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: subColor,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

