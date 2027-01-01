import 'package:flutter/material.dart';

import '../services/app_data.dart';
import '../widgets/coptic_glass.dart';
import 'reading_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Future<void> _confirmDelete(
      BuildContext context, String book, String chapter) async {
    final isDark = AppData.darkMode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor:
              isDark ? const Color(0xFF252B30) : const Color(0xFFFFF8EA),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFE78132), size: 26),
              SizedBox(width: 8),
              Text(
                'تأكيد الحذف',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ],
          ),
          content: Text(
            'هل أنت متأكد من حذف قراءة "$book - الإصحاح $chapter" من السجل وإلغاء تعليمه كمقروء؟',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFFF1EDE5) : const Color(0xFF4A3427),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء',
                  style: TextStyle(
                      color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'حذف',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final chNum = int.tryParse(chapter) ?? 1;
      await AppData.setCompleted(book, chNum, false);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم حذف $book إصحاح $chapter من السجل 🗑️'),
            backgroundColor: const Color(0xFF6D4C41),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = AppData.completionTimes.entries.toList()
      ..sort(
        (a, b) => b.value.compareTo(a.value),
      );

    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CopticBackground(
        child: Scaffold(
          backgroundColor: isCoptic
              ? Colors.transparent
              : (isDark ? const Color(0xFF171A1F) : const Color(0xFFF4EBDD)),
          appBar: AppBar(
            title: const Text('سجل القراءة'),
            centerTitle: true,
            backgroundColor: isCoptic
                ? const Color(0x6618100A)
                : (isDark
                    ? const Color(0xDD2C3338)
                    : const Color(0xFFA78A62)),
            foregroundColor: isCoptic
                ? CopticColors.ivoryText
                : (isDark
                    ? const Color(0xFFF1EDE5)
                    : const Color(0xFF764622)),
            elevation: 0,
          ),
          body: history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 64,
                        color: isCoptic
                            ? CopticColors.goldAccent.withValues(alpha: 0.5)
                            : (isDark
                                ? const Color(0x55FFFFFF)
                                : const Color(0x55764622)),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'لا يوجد سجل قراءة حتى الآن',
                        style: TextStyle(
                          fontSize: 17,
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
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    final parts = item.key.split('|');
                    final book = parts[0];
                    final chapter = parts.length > 1 ? parts[1] : '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: isCoptic
                            ? const Color(0xD6140D07)
                            : (isDark
                                ? const Color(0xFF252B30)
                                : const Color(0xFFFFF8EA)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCoptic
                              ? const Color(0x99E5B56A)
                              : (isDark
                                  ? const Color(0x445D8B87)
                                  : const Color(0x668B6A3E)),
                          width: isCoptic ? 1.2 : 1.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          final chNum = int.tryParse(chapter) ?? 1;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReadingScreen(
                                bookName: book,
                                chapterNumber: chNum,
                              ),
                            ),
                          ).then((_) {
                            if (mounted) setState(() {});
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: isCoptic
                                    ? const Color(0xFFE5B56A)
                                    : const Color(0xFF4CAF50),
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: isCoptic
                                            ? CopticColors.ivoryText
                                            : (isDark
                                                ? const Color(0xFFF1EDE5)
                                                : const Color(0xFF4A3427)),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'الإصحاح $chapter',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isCoptic
                                            ? CopticColors.brightGold
                                            : const Color(0xFFE78132),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(item.value),
                                      style: TextStyle(
                                        color: isCoptic
                                            ? CopticColors.subGoldText
                                            : (isDark
                                                ? const Color(0x99F1EDE5)
                                                : const Color(0x994A3427)),
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFE53935),
                                  size: 23,
                                ),
                                tooltip: 'حذف من السجل',
                                onPressed: () =>
                                    _confirmDelete(context, book, chapter),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year - $hour:$minute';
  }
}
