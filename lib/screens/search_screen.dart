import 'dart:async';

import 'package:flutter/material.dart';

import '../models/bible_search_result.dart';
import '../services/app_data.dart';
import '../services/bible_text_service.dart';
import '../widgets/coptic_glass.dart';
import 'reading_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  List<BibleSearchResult> results = [];
  bool searching = false;
  Timer? _searchDebounce;
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_scheduleSearch);
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();

    final query = searchController.text.trim();

    if (query.isEmpty || query.length < 2) {
      if (mounted) {
        setState(() {
          results = [];
          searching = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        searching = true;
      });
    }

    _searchDebounce = Timer(const Duration(seconds: 3), () {
      _search(query);
    });
  }

  void _searchImmediate() {
    _searchDebounce?.cancel();
    final query = searchController.text.trim();
    if (query.length >= 2) {
      _search(query);
    }
  }

  Future<void> _search(String query) async {
    final requestId = ++_searchRequestId;

    if (mounted) {
      setState(() => searching = true);
    }

    final found = await BibleTextService.searchAll(query);

    if (!mounted || requestId != _searchRequestId) {
      return;
    }

    setState(() {
      results = found;
      searching = false;
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchRequestId++;
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic ? Colors.transparent : null,
          appBar: AppBar(
            title: const Text('البحث في الكتاب المقدس'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark
                    ? const Color(0xDD2C3338)
                    : const Color.fromARGB(217, 63, 216, 137)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                    ? const Color(0xFFF1EDE5)
                    : const Color.fromARGB(255, 210, 127, 63)),
            elevation: 0,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: searchController,
                  textDirection: TextDirection.rtl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchImmediate(),
                  style: TextStyle(
                    color: isCoptic
                        ? CopticColors.ivoryText
                        : (isDark
                            ? const Color(0xFFF1EDE5)
                            : const Color.fromARGB(255, 204, 132, 73)),
                  ),
                  cursorColor: isCoptic
                      ? CopticColors.goldAccent
                      : (isDark
                          ? const Color(0xFFF1EDE5)
                          : const Color.fromARGB(255, 210, 127, 63)),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن كلمة أو عبارة في الكتاب المقدس...',
                    hintStyle: TextStyle(
                      color: isCoptic
                          ? CopticColors.subGoldText.withValues(alpha: 0.6)
                          : (isDark
                              ? const Color(0xFFC8C0B5)
                              : const Color.fromARGB(255, 213, 136, 69)),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isCoptic
                          ? CopticColors.goldAccent
                          : (isDark
                              ? const Color(0xFFE0D8CC)
                              : const Color.fromARGB(255, 213, 122, 53)),
                    ),
                    filled: true,
                    fillColor: isCoptic
                        ? const Color(0xD6140D07)
                        : (isDark
                            ? const Color(0xFF3A4045)
                            : const Color(0xE8F8F0E3)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: isCoptic
                            ? const Color(0x77E5B56A)
                            : const Color.fromARGB(102, 238, 176, 96),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: isCoptic
                            ? const Color(0x77E5B56A)
                            : const Color.fromARGB(102, 251, 184, 97),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: searching
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: isCoptic
                                    ? CopticColors.goldAccent
                                    : const Color.fromARGB(255, 244, 156, 88),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'جاري البحث...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isCoptic
                                    ? CopticColors.ivoryText
                                    : (isDark
                                        ? const Color(0xFFF1EDE5)
                                        : const Color(0xFF764622)),
                              ),
                            ),
                          ],
                        ),
                      )
                    : searchController.text.trim().isEmpty
                        ? Center(
                            child: Text(
                              'اكتب كلمة للبحث في الكتاب المقدس كله',
                              style: TextStyle(
                                fontSize: 17,
                                color: isCoptic
                                    ? CopticColors.subGoldText
                                    : null,
                              ),
                            ),
                          )
                        : results.isEmpty
                            ? Center(
                                child: Text(
                                  'لا توجد نتائج',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isCoptic
                                        ? CopticColors.ivoryText
                                        : null,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: results.length,
                                itemBuilder: (context, index) {
                                  final r = results[index];

                                  return GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ReadingScreen(
                                          bookName: r.bookName,
                                          chapterNumber: r.chapter,
                                          initialVerse:
                                              r.isTitle ? null : r.verse,
                                        ),
                                      ),
                                    ),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: isCoptic
                                            ? const Color(0xD6140D07)
                                            : (isDark
                                                ? const Color(0xFF252B30)
                                                : const Color(0xE8F8F0E3)),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isCoptic
                                              ? const Color(0x99E5B56A)
                                              : const Color.fromARGB(
                                                  102, 252, 184, 95),
                                          width: isCoptic ? 1.2 : 1.0,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.isTitle
                                                ? '${r.bookName} ${r.chapter} • عنوان'
                                                : '${r.bookName} ${r.chapter}:${r.verse}',
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: isCoptic
                                                  ? CopticColors.brightGold
                                                  : const Color.fromARGB(
                                                      255, 246, 159, 92),
                                            ),
                                          ),
                                          const SizedBox(height: 7),
                                          Text(
                                            r.text,
                                            maxLines: 4,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 17,
                                              height: 1.5,
                                              color: isCoptic
                                                  ? CopticColors.ivoryText
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
