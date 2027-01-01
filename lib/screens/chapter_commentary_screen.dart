import 'package:flutter/material.dart';

import '../data/bible_books.dart';
import '../data/canonical_books.dart';
import '../models/commentary_models.dart';
import '../services/app_data.dart';
import '../services/bible_citation_parser.dart';
import '../services/commentary_service.dart';
import '../widgets/commentary_blocks_view.dart';
import '../widgets/commentator_switcher.dart';
import '../widgets/coptic_glass.dart';
import 'reading_screen.dart';

/// Full-screen reader for a chapter commentary (or [chapterNumber] == 0 for the book's full patristic intro).
class ChapterCommentaryScreen extends StatefulWidget {
  final String bookName;

  /// Use `0` to display the full detailed book introduction.
  final int chapterNumber;
  final String? initialAuthor;
  final bool showOpenBibleButton;

  /// Optional target verse to scroll to directly at the top of the screen (anchor scroll).
  final int? initialVerse;

  /// Optional target anchor ID to scroll to directly.
  final String? initialAnchor;

  const ChapterCommentaryScreen({
    super.key,
    required this.bookName,
    required this.chapterNumber,
    this.initialAuthor,
    this.showOpenBibleButton = true,
    this.initialVerse,
    this.initialAnchor,
  });

  @override
  State<ChapterCommentaryScreen> createState() =>
      _ChapterCommentaryScreenState();
}

class _ChapterCommentaryScreenState extends State<ChapterCommentaryScreen> {
  late String _author;
  late int _chapterNumber;
  int? _targetVerse;
  String? _targetAnchor;
  int? _highlightedBlockIndex;
  final Map<int, GlobalKey> _blockKeys = {};
  BookCommentary? _book;
  bool _loading = true;
  double _fontSize = 16.0;
  late final ScrollController _scrollController;

  late final List<int> _chaptersList;

  @override
  void initState() {
    super.initState();
    _chapterNumber = widget.chapterNumber;
    _targetVerse = widget.initialVerse;
    _targetAnchor = widget.initialAnchor;
    _chaptersList = _resolveAvailableChapters(widget.bookName);
    final preferred = widget.initialAuthor ?? AppData.activeCommentator;
    _author = CommentaryService.fallbackAuthorFor(preferred, widget.bookName);

    // If book is already in memory cache, compute estimated offset so the screen
    // opens directly scrolled to the target anchor/verse without ANY jumping lag.
    final cached = CommentaryService.getCachedBook(_author, widget.bookName);
    double initialOffset = 0.0;
    if (cached != null) {
      final sec = _chapterNumber == 0
          ? cached.intro
          : CommentaryService.getChapterSection(
              cached,
              widget.bookName,
              _chapterNumber,
            );
      if (sec != null) {
        if (_targetAnchor != null && _targetAnchor!.isNotEmpty) {
          final anchorIdx = CommentaryService.findAnchorBlockIndex(
            sec,
            _targetAnchor!,
          );
          if (anchorIdx != -1) {
            initialOffset = _calculateEstimatedOffsetForBlock(sec, anchorIdx);
          }
        } else if (_targetVerse != null && _targetVerse! > 0) {
          initialOffset = _calculateEstimatedOffset(sec, _targetVerse!);
        }
      }
    }
    _scrollController = ScrollController(initialScrollOffset: initialOffset);

    _loadAuthor(_author, remember: false);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<int> _resolveAvailableChapters(String name) {
    if (CommentaryService.isPassionWeekBook(name)) {
      return List.generate(25, (i) => i + 1);
    }
    for (final b in oldTestamentBooks) {
      if (b.name == name) return b.availableChapters;
    }
    for (final b in newTestamentBooks) {
      if (b.name == name) return b.availableChapters;
    }
    for (final b in canonicalBooks) {
      if (b.name == name) return b.availableChapters;
    }
    return const [];
  }

  Future<void> _loadAuthor(String authorId, {bool remember = true}) async {
    final targetAuthor = CommentaryService.fallbackAuthorFor(
      authorId,
      widget.bookName,
    );
    if (remember) {
      await AppData.setLastUsedCommentator(targetAuthor);
    }

    final cached = CommentaryService.getCachedBook(
      targetAuthor,
      widget.bookName,
    );
    if (cached != null) {
      if (!mounted) return;
      setState(() {
        _author = targetAuthor;
        _book = cached;
        _loading = false;
      });
      _prefetchReferencedBooks(_activeSection);
      _checkAndScrollToInitialVerse();
      return;
    }

    if (mounted) {
      setState(() {
        _author = targetAuthor;
        _loading = true;
      });
    }

    final loaded = await CommentaryService.loadBook(
      targetAuthor,
      widget.bookName,
    );
    if (!mounted) return;
    setState(() {
      _book = loaded;
      _loading = false;
    });
    _prefetchReferencedBooks(_activeSection);
    _checkAndScrollToInitialVerse();
  }

  void _prefetchReferencedBooks(CommentarySection? section) {
    if (section == null) return;
    for (final b in section.blocks) {
      final citations = BibleCitationParser.extractCitations(
        b.text,
        currentBook: widget.bookName,
        currentChapter: _chapterNumber,
        excludeCurrent: true,
      );
      for (final c in citations) {
        CommentaryService.preloadBook(_author, c.bookName);
      }
    }
  }

  double _calculateEstimatedOffsetForBlock(
    CommentarySection section,
    int targetBlockIndex,
  ) {
    if (targetBlockIndex <= 0) return 0.0;
    double estimated = 50.0;
    for (int i = 0; i < targetBlockIndex && i < section.blocks.length; i++) {
      final len = section.blocks[i].text.length;
      final lines = (len / 35).ceil().clamp(1, 40);
      estimated += (lines * (_fontSize + 7)) + 28.0;
    }
    return estimated;
  }

  double _calculateEstimatedOffset(CommentarySection section, int target) {
    int targetBlockIndex = -1;
    for (int i = 0; i < section.blocks.length; i++) {
      if (section.blocks[i].verses.contains(target)) {
        targetBlockIndex = i;
        break;
      }
    }
    if (targetBlockIndex == -1) {
      int bestMin = -1;
      for (int i = 0; i < section.blocks.length; i++) {
        final v = section.blocks[i].verses;
        if (v.isNotEmpty && v.first <= target && v.first > bestMin) {
          bestMin = v.first;
          targetBlockIndex = i;
        }
      }
    }
    return _calculateEstimatedOffsetForBlock(section, targetBlockIndex);
  }

  void _performScrollToBlock(CommentarySection section, int targetBlockIndex) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final key = _blockKeys[targetBlockIndex];
      if (key?.currentContext != null) {
        await Scrollable.ensureVisible(
          key!.currentContext!,
          alignment: 0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      } else if (_scrollController.hasClients && targetBlockIndex > 1) {
        final estimated = _calculateEstimatedOffsetForBlock(
          section,
          targetBlockIndex,
        );
        _scrollController.jumpTo(
          estimated.clamp(0.0, _scrollController.position.maxScrollExtent),
        );
        await Future.delayed(const Duration(milliseconds: 25));
        final lateKey = _blockKeys[targetBlockIndex];
        if (lateKey?.currentContext != null && mounted) {
          await Scrollable.ensureVisible(
            lateKey!.currentContext!,
            alignment: 0.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
          );
        }
      }

      if (mounted) {
        setState(() {
          _highlightedBlockIndex = targetBlockIndex;
        });
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted && _highlightedBlockIndex == targetBlockIndex) {
            setState(() {
              _highlightedBlockIndex = null;
            });
          }
        });
      }
    });
  }

  void _checkAndScrollToInitialVerse() {
    final section = _activeSection;
    if (section == null || section.blocks.isEmpty) return;

    final anchor = _targetAnchor;
    if (anchor != null && anchor.isNotEmpty) {
      _targetAnchor = null;
      final targetBlockIndex = CommentaryService.findAnchorBlockIndex(
        section,
        anchor,
      );
      if (targetBlockIndex != -1) {
        _performScrollToBlock(section, targetBlockIndex);
        return;
      }
    }

    final target = _targetVerse;
    if (target == null || target <= 0) return;

    int targetBlockIndex = -1;
    for (int i = 0; i < section.blocks.length; i++) {
      if (section.blocks[i].verses.contains(target)) {
        targetBlockIndex = i;
        break;
      }
    }

    if (targetBlockIndex == -1) {
      int bestMin = -1;
      for (int i = 0; i < section.blocks.length; i++) {
        final v = section.blocks[i].verses;
        if (v.isNotEmpty && v.first <= target && v.first > bestMin) {
          bestMin = v.first;
          targetBlockIndex = i;
        }
      }
    }

    if (targetBlockIndex == -1) return;

    _targetVerse = null;
    _performScrollToBlock(section, targetBlockIndex);
  }

  void _goToChapter(int newChapter) {
    setState(() {
      _chapterNumber = newChapter;
      _targetVerse = null;
      _highlightedBlockIndex = null;
      _blockKeys.clear();
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  CommentarySection? get _activeSection {
    final book = _book;
    if (book == null) return null;
    if (_chapterNumber == 0) {
      return book.intro;
    }
    return CommentaryService.getChapterSection(
      book,
      widget.bookName,
      _chapterNumber,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final accentColor = isCoptic
        ? CopticColors.brightGold
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final textColor = isCoptic
        ? CopticColors.ivoryText
        : (isDark ? const Color(0xFFF1EDE5) : const Color(0xFF3E2723));

    final section = _activeSection;
    final chapterIdx = _chaptersList.indexOf(_chapterNumber);
    final prevChapter = chapterIdx > 0 ? _chaptersList[chapterIdx - 1] : null;
    final nextChapter =
        (chapterIdx >= 0 && chapterIdx < _chaptersList.length - 1)
        ? _chaptersList[chapterIdx + 1]
        : null;

    final titleLabel = CommentaryService.isPassionWeekBook(widget.bookName)
        ? (_activeSection?.title.isNotEmpty == true
              ? _activeSection!.title
              : 'آلام وقيامة المسيح')
        : (_chapterNumber == 0
              ? 'مقدمة سفر ${widget.bookName}'
              : '${widget.bookName} — إصحاح $_chapterNumber');

    final cardBg = isCoptic
        ? const Color(0xDE140D07)
        : (isDark ? const Color(0xFF23292E) : const Color(0xFFFBF5EA));
    final cardBorder = isCoptic
        ? const Color(0x88E5B56A)
        : (isDark ? const Color(0x445D8B87) : const Color(0x558B6A3E));
    final subColor = isCoptic
        ? CopticColors.subGoldText
        : (isDark ? Colors.white70 : const Color(0xFF6E5E4E));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: DecoratedBox(
          // Darken backdrop strictly inside commentary reader so edges & chrome stay high-contrast
          decoration: BoxDecoration(
            color: isCoptic ? const Color(0x4D0A0603) : null,
          ),
          child: Scaffold(
            backgroundColor: isCoptic ? Colors.transparent : null,
            appBar: AppBar(
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  titleLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
              centerTitle: true,
              backgroundColor: isCoptic
                  ? const Color(0xAA140D07)
                  : (isDark
                        ? const Color(0xDD2C3338)
                        : const Color(0xFFA78A62)),
              foregroundColor: isCoptic
                  ? CopticColors.ivoryText
                  : (isDark
                        ? const Color(0xFFF1EDE5)
                        : const Color(0xFF764622)),
              elevation: 0,
              actions: [
                IconButton(
                  tooltip: 'تصغير الخط',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  onPressed: () {
                    setState(() {
                      _fontSize = (_fontSize - 1.5).clamp(13.0, 24.0);
                    });
                  },
                  icon: const Icon(Icons.text_decrease_rounded, size: 20),
                ),
                IconButton(
                  tooltip: 'تكبير الخط',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  onPressed: () {
                    setState(() {
                      _fontSize = (_fontSize + 1.5).clamp(13.0, 24.0);
                    });
                  },
                  icon: const Icon(Icons.text_increase_rounded, size: 20),
                ),
                if (widget.showOpenBibleButton &&
                    _chapterNumber > 0 &&
                    !CommentaryService.isPassionWeekBook(widget.bookName))
                  IconButton(
                    tooltip: 'نص الإصحاح',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 38,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReadingScreen(
                            bookName: widget.bookName,
                            chapterNumber: _chapterNumber,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 21),
                  ),
                const SizedBox(width: 4),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: CommentatorSwitcher(
                    selectedAuthor: _author,
                    bookName: widget.bookName,
                    compact: true,
                    onChanged: (id) {
                      if (id != _author) {
                        _loadAuthor(id);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(
                      12,
                      0,
                      12,
                      (_chapterNumber > 0 && _chaptersList.length > 1)
                          ? 10
                          : 14,
                    ),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cardBorder, width: 1.15),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x28000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: _loading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: accentColor,
                              ),
                            )
                          : (section == null || section.blocks.isEmpty)
                          ? _buildEmptyState(accentColor, textColor)
                          : RawScrollbar(
                              controller: _scrollController,
                              thumbVisibility: true,
                              trackVisibility: true,
                              interactive: true,
                              thickness: 9.0,
                              minThumbLength: 52.0,
                              radius: const Radius.circular(8),
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 3,
                              ),
                              thumbColor: accentColor.withValues(alpha: 0.72),
                              trackColor: accentColor.withValues(alpha: 0.12),
                              trackBorderColor: Colors.transparent,
                              child: SelectionArea(
                                child: ListView.builder(
                                  controller: _scrollController,
                                  cacheExtent: 1800,
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    14,
                                    18,
                                    24,
                                  ),
                                  itemCount: section.blocks.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == 0) {
                                      return _buildSectionHeader(
                                        section,
                                        accentColor,
                                        textColor,
                                        subColor,
                                        cardBorder,
                                      );
                                    }
                                    final block = section.blocks[index - 1];
                                    final blockIndex = index - 1;
                                    return RepaintBoundary(
                                      key: _blockKeys.putIfAbsent(
                                        blockIndex,
                                        () => GlobalKey(),
                                      ),
                                      child: CommentaryBlockTile(
                                        block: block,
                                        fontSize: _fontSize,
                                        currentBook: widget.bookName,
                                        currentChapter: _chapterNumber,
                                        isHighlighted:
                                            _highlightedBlockIndex ==
                                            blockIndex,
                                        onCitationTap: (citation) {
                                          if (citation.bookName ==
                                                  widget.bookName &&
                                              citation.chapter ==
                                                  _chapterNumber) {
                                            _targetVerse = citation.startVerse;
                                            _checkAndScrollToInitialVerse();
                                          } else {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ChapterCommentaryScreen(
                                                      bookName:
                                                          citation.bookName,
                                                      chapterNumber:
                                                          citation.chapter,
                                                      initialVerse:
                                                          citation.startVerse,
                                                    ),
                                              ),
                                            );
                                          }
                                        },
                                        onLinkTap: (link) {
                                          if (link.book != null &&
                                              (link.book != widget.bookName ||
                                                  link.chapter !=
                                                      _chapterNumber)) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ChapterCommentaryScreen(
                                                      bookName: link.book!,
                                                      chapterNumber:
                                                          link.chapter ?? 1,
                                                      initialAnchor:
                                                          link.anchor,
                                                      initialVerse: link.verse,
                                                    ),
                                              ),
                                            );
                                          } else if (link.anchor != null) {
                                            final anchorIdx =
                                                CommentaryService.findAnchorBlockIndex(
                                                  section,
                                                  link.anchor!,
                                                );
                                            if (anchorIdx != -1) {
                                              _performScrollToBlock(
                                                section,
                                                anchorIdx,
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                if (_chapterNumber > 0 && _chaptersList.length > 1)
                  _buildBottomNavBar(
                    prevChapter: prevChapter,
                    nextChapter: nextChapter,
                    accentColor: accentColor,
                    textColor: textColor,
                    isCoptic: isCoptic,
                    isDark: isDark,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    CommentarySection section,
    Color accentColor,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    final authorName = CommentaryService.commentatorName(_author);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 19,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authorName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  if (section.title.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      section.title,
                      style: TextStyle(fontSize: 12.5, color: subColor),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(height: 1, color: borderColor.withValues(alpha: 0.45)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildEmptyState(Color accentColor, Color textColor) {
    final otherAuthor = _author == 'fikry' ? 'tadros' : 'fikry';
    final otherAvailable = CommentaryService.isAvailable(
      otherAuthor,
      widget.bookName,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories_outlined, size: 48, color: accentColor),
            const SizedBox(height: 12),
            Text(
              _chapterNumber == 0
                  ? 'لا توجد مقدمة منفصلة منشورة عند ${CommentaryService.commentatorShortName(_author)} لهذا السفر.'
                  : 'لم يتم العثور على تفسير لهذا الإصحاح عند ${CommentaryService.commentatorShortName(_author)}.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, color: textColor, height: 1.6),
            ),
            if (otherAvailable) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _loadAuthor(otherAuthor),
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(
                  'اعرض بتفسير ${CommentaryService.commentatorName(otherAuthor)}',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: AppData.copticTheme
                      ? const Color(0xFF1A0F07)
                      : Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar({
    required int? prevChapter,
    required int? nextChapter,
    required Color accentColor,
    required Color textColor,
    required bool isCoptic,
    required bool isDark,
  }) {
    final bg = isCoptic
        ? const Color(0xEE180F08)
        : (isDark ? const Color(0xFF1F252A) : const Color(0xFFF3E7D4));
    final border = isCoptic
        ? const Color(0x66E5B56A)
        : (isDark ? const Color(0x33FFFFFF) : const Color(0x448B6A3E));

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          border: Border(top: BorderSide(color: border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: prevChapter != null
                  ? () => _goToChapter(prevChapter)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
              label: Text(
                prevChapter != null ? 'إصحاح $prevChapter' : 'السابق',
              ),
              style: TextButton.styleFrom(foregroundColor: accentColor),
            ),
            Text(
              '$_chapterNumber / ${_chaptersList.length}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textColor.withValues(alpha: 0.78),
              ),
            ),
            TextButton.icon(
              onPressed: nextChapter != null
                  ? () => _goToChapter(nextChapter)
                  : null,
              label: Text(
                nextChapter != null ? 'إصحاح $nextChapter' : 'التالي',
              ),
              icon: const Icon(Icons.chevron_right_rounded),
              style: TextButton.styleFrom(foregroundColor: accentColor),
            ),
          ],
        ),
      ),
    );
  }
}
