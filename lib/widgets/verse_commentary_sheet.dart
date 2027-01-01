import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/commentary_models.dart';
import '../screens/chapter_commentary_screen.dart';
import '../screens/edit_meditation_screen.dart';
import '../services/app_data.dart';
import '../services/bible_citation_parser.dart';
import '../services/bible_text_service.dart';
import '../services/commentary_service.dart';
import 'commentary_blocks_view.dart';
import 'commentator_switcher.dart';
import 'coptic_glass.dart';

/// Opens a fast, draggable bottom sheet displaying the commentary for [initialVerses]
/// with instant switching between Fr. Antonios Fikry and Fr. Tadros Yacoub Malaty.
Future<void> showVerseCommentarySheet(
  BuildContext context, {
  required String bookName,
  required int chapterNumber,
  required List<int> initialVerses,
  String? initialVerseText,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    useSafeArea: true,
    builder: (ctx) => _VerseCommentarySheetBody(
      bookName: bookName,
      chapterNumber: chapterNumber,
      initialVerses: initialVerses,
      initialVerseText: initialVerseText,
    ),
  );
}

class _VerseCommentarySheetBody extends StatefulWidget {
  final String bookName;
  final int chapterNumber;
  final List<int> initialVerses;
  final String? initialVerseText;

  const _VerseCommentarySheetBody({
    required this.bookName,
    required this.chapterNumber,
    required this.initialVerses,
    this.initialVerseText,
  });

  @override
  State<_VerseCommentarySheetBody> createState() =>
      _VerseCommentarySheetBodyState();
}

class _VerseCommentarySheetBodyState extends State<_VerseCommentarySheetBody> {
  late String _author;
  late List<int> _selectedVerses;
  late final List<String> _chapterVerses;

  BookCommentary? _book;
  bool _loading = true;
  VerseCommentaryMatch? _match;

  @override
  void initState() {
    super.initState();
    _selectedVerses = (widget.initialVerses.toSet().toList()..sort());
    if (_selectedVerses.isEmpty) _selectedVerses = [1];

    _chapterVerses = BibleTextService.getChapterVerses(
      widget.bookName,
      widget.chapterNumber,
    );

    _author = CommentaryService.fallbackAuthorFor(
      AppData.activeCommentator,
      widget.bookName,
    );
    _loadCommentary(_author, remember: false);
  }

  Future<void> _loadCommentary(String authorId, {bool remember = true}) async {
    final resolved =
        CommentaryService.fallbackAuthorFor(authorId, widget.bookName);
    if (remember) {
      await AppData.setLastUsedCommentator(resolved);
    }

    final cached = CommentaryService.getCachedBook(resolved, widget.bookName);
    if (cached != null) {
      _author = resolved;
      _book = cached;
      _loading = false;
      _recomputeMatch();
      if (mounted) setState(() {});
      return;
    }

    if (mounted) {
      setState(() {
        _author = resolved;
        _loading = true;
      });
    }

    final loaded = await CommentaryService.loadBook(resolved, widget.bookName);
    if (!mounted) return;
    _book = loaded;
    _loading = false;
    _recomputeMatch();

    final passionLink = _match?.blocks
        .expand((b) => b.links)
        .where((l) => l.book == 'آلام وقيامة المسيح' && l.chapter != null)
        .firstOrNull;
    if (passionLink != null) {
      final passionBook =
          await CommentaryService.loadBook(resolved, 'آلام وقيامة المسيح');
      if (passionBook != null && mounted) {
        _recomputeMatch();
      }
    }

    setState(() {});
  }

  void _recomputeMatch() {
    final book = _book;
    if (book == null) {
      _match = null;
      return;
    }
    final section = CommentaryService.getChapterSection(
      book,
      widget.bookName,
      widget.chapterNumber,
    );
    if (section == null) {
      _match = null;
      return;
    }
    _match = CommentaryService.extractVerseBlocks(section, _selectedVerses);

    // If the matched blocks link to Passion Week, enrich with the authentic commentary blocks
    final passionLink = _match?.blocks
        .expand((b) => b.links)
        .where((l) => l.book == 'آلام وقيامة المسيح' && l.chapter != null)
        .firstOrNull;
    if (passionLink != null) {
      final passionBook =
          CommentaryService.getCachedBook(_author, 'آلام وقيامة المسيح');
      if (passionBook != null) {
        final passionSec = passionBook.chapters[passionLink.chapter!];
        if (passionSec != null && passionLink.anchor != null) {
          final extracted = CommentaryService.extractAnchorBlocks(
            passionSec,
            passionLink.anchor!,
          );
          if (extracted.isNotEmpty) {
            _match = VerseCommentaryMatch(
              blocks: [
                ..._match!.blocks,
                ...extracted,
              ],
              isExact: true,
              matchedVerses: _match!.matchedVerses,
            );
          }
        }
      } else {
        CommentaryService.preloadBook(_author, 'آلام وقيامة المسيح');
      }
    }

    if (_match != null && _match!.blocks.isNotEmpty) {
      for (final b in _match!.blocks) {
        final citations = BibleCitationParser.extractCitations(
          b.text,
          currentBook: widget.bookName,
          currentChapter: widget.chapterNumber,
          excludeCurrent: true,
        );
        for (final c in citations) {
          CommentaryService.preloadBook(_author, c.bookName);
        }
      }
    }
  }

  void _stepVerse(int delta) {
    final total = _chapterVerses.length;
    final currentFirst = _selectedVerses.first;
    final next = currentFirst + delta;
    if (next < 1) return;
    if (total > 0 && next > total) return;
    setState(() {
      _selectedVerses = [next];
      _recomputeMatch();
    });
  }

  String _getSelectedVerseText() {
    if (widget.initialVerseText != null &&
        _selectedVerses.length == widget.initialVerses.length &&
        _selectedVerses.first ==
            (widget.initialVerses.isNotEmpty
                ? widget.initialVerses.first
                : 1)) {
      return widget.initialVerseText!;
    }
    if (_chapterVerses.isEmpty) return '';
    return _selectedVerses
        .where((v) => v >= 1 && v <= _chapterVerses.length)
        .map((v) => '$v ${_chapterVerses[v - 1]}')
        .join(' ');
  }

  String _verseRefLabel() {
    if (_selectedVerses.length == 1) {
      return '${widget.bookName} ${widget.chapterNumber} : ${_selectedVerses.first}';
    }
    return '${widget.bookName} ${widget.chapterNumber} : ${_selectedVerses.first} - ${_selectedVerses.last}';
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final bg = isCoptic
        ? const Color(0xFA140D07)
        : (isDark ? const Color(0xFF21272C) : const Color(0xFFFFF8EA));
    final borderColor = isCoptic
        ? const Color(0x99E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x668B6A3E));
    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF3E2723));
    final subColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white60 : const Color(0xFF6E5E4E));

    final verseText = _getSelectedVerseText();
    final canGoPrev = _selectedVerses.first > 1;
    final canGoNext =
        _chapterVerses.isEmpty || _selectedVerses.last < _chapterVerses.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        initialChildSize: 0.74,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (ctx, scrollController) {
          return RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                color: bg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: borderColor, width: 1.2),
                  left: BorderSide(color: borderColor, width: 0.7),
                  right: BorderSide(color: borderColor, width: 0.7),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 19,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تفسير الآية',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: subColor,
                                ),
                              ),
                              Text(
                                _verseRefLabel(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'الآية السابقة',
                          onPressed: canGoPrev ? () => _stepVerse(-1) : null,
                          icon: const Icon(Icons.keyboard_arrow_up_rounded),
                          color: accentColor,
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          tooltip: 'الآية التالية',
                          onPressed: canGoNext ? () => _stepVerse(1) : null,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          color: accentColor,
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          tooltip: 'إغلاق',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded, size: 20),
                          color: subColor,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                    child: CommentatorSwitcher(
                      selectedAuthor: _author,
                      bookName: widget.bookName,
                      compact: true,
                      onChanged: (id) {
                        if (id != _author) {
                          _loadCommentary(id);
                        }
                      },
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: borderColor.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: _loading
                        ? Center(
                            child: CircularProgressIndicator(color: accentColor),
                          )
                        : RawScrollbar(
                            controller: scrollController,
                            thumbVisibility: true,
                            interactive: true,
                            thickness: 7.0,
                            minThumbLength: 42.0,
                            radius: const Radius.circular(6),
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 3,
                            ),
                            thumbColor: accentColor.withValues(alpha: 0.65),
                            child: ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                              children: [
                              if (verseText.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.09),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: accentColor.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    '« $verseText »',
                                    textAlign: TextAlign.justify,
                                    style: AppData.getBibleTextStyle(
                                      fontSize: 16,
                                      height: 1.65,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              if (_match == null || _match!.blocks.isEmpty)
                                _buildNoDataCard(accentColor, textColor)
                              else ...[
                                if (!_match!.isExact)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          accentColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline_rounded,
                                          size: 16,
                                          color: accentColor,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            _match!.isChapterIntroFallback
                                                ? 'يبدأ المفسر هذا الجزء بمقدمة عامة للإصحاح، ويمكنك قراءة التفسير الكامل للإصحاح بالأسفل.'
                                                : 'يشرح المفسر هذه الآيات كمجموعة واحدة (${_match!.matchedVerses.first} - ${_match!.matchedVerses.last}).',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: subColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                CommentaryBlocksColumn(
                                  blocks: _match!.blocks,
                                  fontSize: 15.5,
                                  currentBook: widget.bookName,
                                  currentChapter: widget.chapterNumber,
                                  onLinkTap: (link) {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ChapterCommentaryScreen(
                                          bookName:
                                              link.book ?? widget.bookName,
                                          chapterNumber: link.chapter ??
                                              widget.chapterNumber,
                                          initialAuthor: _author,
                                          initialAnchor: link.anchor,
                                          initialVerse: link.verse,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: borderColor.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                final passionLink = _match?.blocks
                                    .expand((b) => b.links)
                                    .where((l) =>
                                        l.book == 'آلام وقيامة المسيح' &&
                                        l.chapter != null)
                                    .firstOrNull;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChapterCommentaryScreen(
                                      bookName: passionLink?.book ??
                                          widget.bookName,
                                      chapterNumber: passionLink?.chapter ??
                                          widget.chapterNumber,
                                      initialAuthor: _author,
                                      initialAnchor: passionLink?.anchor,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.auto_stories_outlined,
                                size: 17,
                              ),
                              label: Text(
                                _match?.blocks.any((b) => b.links.any((l) =>
                                            l.book == 'آلام وقيامة المسيح')) ==
                                        true
                                    ? 'تفسير أسبوع الآلام كاملاً'
                                    : 'الإصحاح كله',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: accentColor,
                                side: BorderSide(
                                  color: accentColor.withValues(alpha: 0.55),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final commentSnippet = (_match?.blocks ?? [])
                                    .where((b) =>
                                        b.type ==
                                            CommentaryBlockType.paragraph ||
                                        b.type == CommentaryBlockType.quote)
                                    .map((b) => b.text)
                                    .take(2)
                                    .join('\n\n');
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditMeditationScreen(
                                      initialVerse: verseText.isNotEmpty
                                          ? verseText
                                          : _verseRefLabel(),
                                      initialReference: _verseRefLabel(),
                                      initialBook: widget.bookName,
                                      initialChapter: widget.chapterNumber,
                                      initialContent: commentSnippet.isNotEmpty
                                          ? 'من تفسير ${CommentaryService.commentatorName(_author)}:\n$commentSnippet\n\nتأملي الشخصي:\n'
                                          : null,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_note_rounded,
                                  size: 18),
                              label: const Text(
                                'حول لتأمل',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: isCoptic
                                    ? const Color(0xFF1A0F07)
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'نسخ التفسير',
                            onPressed: (_match == null || _match!.blocks.isEmpty)
                                ? null
                                : () {
                                    final commentText = _match!.blocks
                                        .map((b) => b.author != null
                                            ? '«${b.text}» — ${b.author}'
                                            : b.text)
                                        .join('\n\n');
                                    final payload =
                                        '${_verseRefLabel()}\n${verseText.isNotEmpty ? "« $verseText »\n\n" : ""}تفسير ${CommentaryService.commentatorName(_author)}:\n$commentText';
                                    Clipboard.setData(
                                        ClipboardData(text: payload));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم نسخ الآية وتفسيرها'),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                            icon: Icon(Icons.copy_rounded, color: accentColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoDataCard(Color accentColor, Color textColor) {
    final other = _author == 'fikry' ? 'tadros' : 'fikry';
    final otherOk = CommentaryService.isAvailable(other, widget.bookName);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(Icons.menu_book_outlined, size: 40, color: accentColor),
          const SizedBox(height: 10),
          Text(
            'لا يتوفر تفسير منفصل لهذه الآية عند ${CommentaryService.commentatorShortName(_author)}.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.5, color: textColor, height: 1.5),
          ),
          if (otherOk) ...[
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _loadCommentary(other),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: AppData.copticTheme
                    ? const Color(0xFF1A0F07)
                    : Colors.white,
              ),
              child: Text(
                'جرّب ${CommentaryService.commentatorName(other)}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
