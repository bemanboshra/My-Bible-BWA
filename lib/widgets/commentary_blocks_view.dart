import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/commentary_models.dart';
import '../screens/chapter_commentary_screen.dart';
import '../services/app_data.dart';
import '../services/bible_citation_parser.dart';
import 'coptic_glass.dart';

/// Builds a styled widget for a single [CommentaryBlock].
class CommentaryBlockTile extends StatelessWidget {
  final CommentaryBlock block;
  final double fontSize;
  final String? currentBook;
  final int? currentChapter;
  final bool isHighlighted;
  final void Function(BiblicalCitation citation)? onCitationTap;
  final void Function(CommentaryLink link)? onLinkTap;

  const CommentaryBlockTile({
    super.key,
    required this.block,
    this.fontSize = 15.5,
    this.currentBook,
    this.currentChapter,
    this.isHighlighted = false,
    this.onCitationTap,
    this.onLinkTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF332219));
    final subColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white60 : const Color(0xFF6E5E4E));

    final citations = BibleCitationParser.extractCitations(
      block.text,
      currentBook: currentBook,
      currentChapter: currentChapter,
      excludeCurrent: true,
    );

    Widget content;

    switch (block.type) {
      case CommentaryBlockType.heading:
        content = Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  block.text,
                  style: TextStyle(
                    fontSize: fontSize + 1.5,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
        );
        break;

      case CommentaryBlockType.verseText:
        final verseBadge = _formatVersesBadge(block.verses);
        content = Container(
          margin: const EdgeInsets.only(top: 10, bottom: 10),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isCoptic ? 0.10 : 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (verseBadge != null) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      verseBadge,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                ),
              ],
              Text(
                block.text,
                textAlign: TextAlign.start,
                style: AppData.getBibleTextStyle(
                  fontSize: fontSize + 0.5,
                  height: 1.72,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        );
        break;

      case CommentaryBlockType.quote:
        content = Container(
          margin: const EdgeInsets.only(top: 8, bottom: 10),
          padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
          decoration: BoxDecoration(
            color: isCoptic
                ? const Color(0x66291A0D)
                : (isDark
                    ? const Color(0xFF1B2126)
                    : const Color(0xFFF3E8D7)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.30),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    size: 18,
                    color: accentColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      block.text,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: fontSize - 0.5,
                        height: 1.75,
                        color: textColor.withValues(alpha: 0.95),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      final copyStr = block.author != null &&
                              block.author!.isNotEmpty
                          ? '« ${block.text} »\n— ${block.author}'
                          : block.text;
                      Clipboard.setData(ClipboardData(text: copyStr));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ القول الآبائي'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.copy_rounded, size: 13, color: subColor),
                          const SizedBox(width: 4),
                          Text(
                            'نسخ',
                            style: TextStyle(fontSize: 11, color: subColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (block.author != null && block.author!.isNotEmpty)
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '— ${block.author}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        break;

      case CommentaryBlockType.paragraph:
        content = Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                block.text,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1.82,
                  color: textColor,
                ),
              ),
              if (block.links.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildStructuredLinksCard(
                  context: context,
                  links: block.links,
                  accentColor: accentColor,
                  isCoptic: isCoptic,
                  textColor: textColor,
                  subColor: subColor,
                ),
              ] else if (citations.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildCitationsCard(
                  context: context,
                  citations: citations,
                  accentColor: accentColor,
                  isCoptic: isCoptic,
                  textColor: textColor,
                  subColor: subColor,
                ),
              ],
            ],
          ),
        );
        break;
    }

    if (isHighlighted) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: isCoptic ? 0.20 : 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor,
            width: 1.8,
          ),
        ),
        child: content,
      );
    }

    return content;
  }

  Widget _buildStructuredLinksCard({
    required BuildContext context,
    required List<CommentaryLink> links,
    required Color accentColor,
    required bool isCoptic,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isCoptic ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.link_rounded,
                size: 16,
                color: accentColor,
              ),
              const SizedBox(width: 6),
              Text(
                'روابط التفسير المباشر (اضغط للانتقال للتفسير):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final link in links) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () {
                  if (onLinkTap != null) {
                    onLinkTap!(link);
                  } else if (link.book != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChapterCommentaryScreen(
                          bookName: link.book!,
                          chapterNumber: link.chapter ?? 1,
                          initialAnchor: link.anchor,
                          initialVerse: link.verse,
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isCoptic ? 0.20 : 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 18,
                        color: accentColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              link.text,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                height: 1.35,
                              ),
                            ),
                            if (link.book != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                link.book == 'آلام وقيامة المسيح'
                                    ? 'كتاب آلام وقيامة المسيح - الجزء ${link.chapter ?? 1}'
                                    : 'إنجيل ${link.book} ${link.chapter ?? 1}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: subColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCitationsCard({
    required BuildContext context,
    required List<BiblicalCitation> citations,
    required Color accentColor,
    required bool isCoptic,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isCoptic ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.link_rounded,
                size: 16,
                color: accentColor,
              ),
              const SizedBox(width: 6),
              Text(
                'روابط التفسير المباشر (اضغط للانتقال للتفسير):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final citation in citations) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () {
                  if (onCitationTap != null) {
                    onCitationTap!(citation);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChapterCommentaryScreen(
                          bookName: citation.bookName,
                          chapterNumber: citation.chapter,
                          initialVerse: citation.startVerse,
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isCoptic ? 0.18 : 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: accentColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          citation.actionButtonLabel,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String? _formatVersesBadge(List<int> verses) {
    if (verses.isEmpty) return null;
    if (verses.length == 1) return 'آية ${verses.first}';
    return 'آيات ${verses.first} - ${verses.last}';
  }
}

/// Renders a short non-virtualized list of commentary blocks (for bottom sheets).
class CommentaryBlocksColumn extends StatelessWidget {
  final List<CommentaryBlock> blocks;
  final double fontSize;
  final String? currentBook;
  final int? currentChapter;
  final void Function(BiblicalCitation citation)? onCitationTap;
  final void Function(CommentaryLink link)? onLinkTap;

  const CommentaryBlocksColumn({
    super.key,
    required this.blocks,
    this.fontSize = 15.5,
    this.currentBook,
    this.currentChapter,
    this.onCitationTap,
    this.onLinkTap,
  });

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in blocks)
            CommentaryBlockTile(
              block: b,
              fontSize: fontSize,
              currentBook: currentBook,
              currentChapter: currentChapter,
              onCitationTap: onCitationTap,
              onLinkTap: onLinkTap,
            ),
        ],
      ),
    );
  }
}
