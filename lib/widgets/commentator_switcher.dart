import 'package:flutter/material.dart';

import '../services/app_data.dart';
import '../services/commentary_service.dart';
import 'coptic_glass.dart';

/// Sleek segmented switcher between Father Antonios Fikry and Father Tadros Yacoub Malaty.
class CommentatorSwitcher extends StatelessWidget {
  final String selectedAuthor;
  final String? bookName;
  final ValueChanged<String> onChanged;
  final bool compact;

  const CommentatorSwitcher({
    super.key,
    required this.selectedAuthor,
    required this.onChanged,
    this.bookName,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCoptic = AppData.copticTheme;
    final isDark = AppData.darkMode;

    final containerBg = isCoptic
        ? const Color(0xCC160E08)
        : (isDark ? const Color(0xFF1A2025) : const Color(0xFFF1E6D4));
    final borderColor = isCoptic
        ? const Color(0x77E5B56A)
        : (isDark ? const Color(0x33FFFFFF) : const Color(0x448B6A3E));
    final activeBg = isCoptic
        ? const Color(0xFFE5B56A)
        : (isDark ? const Color(0xFFE78132) : const Color(0xFF764622));
    final activeTextColor =
        isCoptic ? const Color(0xFF1A0F07) : Colors.white;
    final inactiveTextColor = isCoptic
        ? CopticColors.ivoryText.withValues(alpha: 0.82)
        : (isDark ? Colors.white70 : const Color(0xFF4A3427));

    final tadrosAvailable =
        bookName == null || CommentaryService.isAvailable('tadros', bookName!);

    final commentators = <({
      String id,
      String label,
      String? subtitle,
      bool enabled,
    })>[
      (
        id: 'fikry',
        label: 'القمص أنطونيوس فكري',
        subtitle: compact ? null : 'التفسير التطبيقي والروحي',
        enabled: true,
      ),
      (
        id: 'tadros',
        label: 'القمص تادرس يعقوب',
        subtitle: compact
            ? null
            : (tadrosAvailable
                ? 'التفسير الآبائي والتاريخي'
                : 'غير متاح لهذا السفر'),
        enabled: tadrosAvailable,
      ),
    ];

    return RepaintBoundary(
      child: Container(
        padding: EdgeInsets.all(compact ? 3 : 4),
        decoration: BoxDecoration(
          color: containerBg,
          borderRadius: BorderRadius.circular(compact ? 14 : 16),
          border: Border.all(color: borderColor, width: 1.1),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = 4.0;
            final available = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final minChipWidth =
                ((available - gap * (commentators.length - 1)) /
                        commentators.length)
                    .clamp(156.0, 260.0);

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (int i = 0; i < commentators.length; i++) ...[
                    if (i > 0) const SizedBox(width: gap),
                    ConstrainedBox(
                      constraints: BoxConstraints(minWidth: minChipWidth),
                      child: _SegmentButton(
                        label: commentators[i].label,
                        subtitle: commentators[i].subtitle,
                        isSelected: selectedAuthor == commentators[i].id,
                        enabled: commentators[i].enabled,
                        activeBg: activeBg,
                        activeTextColor: activeTextColor,
                        inactiveTextColor: inactiveTextColor,
                        compact: compact,
                        onTap: () {
                          final item = commentators[i];
                          if (item.enabled) {
                            onChanged(item.id);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'هذا السفر من الأسفار القانونية التي يتوفر لها تفسير القمص أنطونيوس فكري فقط.',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool isSelected;
  final bool enabled;
  final Color activeBg;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final bool compact;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    this.subtitle,
    required this.isSelected,
    required this.enabled,
    required this.activeBg,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? activeTextColor
        : (enabled
            ? inactiveTextColor
            : inactiveTextColor.withValues(alpha: 0.4));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 11 : 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 8 : 9,
          ),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(compact ? 11 : 12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    enabled ? Icons.auto_stories_rounded : Icons.lock_outline,
                    size: compact ? 13.5 : 14.5,
                    color: color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: compact ? 11.5 : 12.0,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isSelected
                        ? activeTextColor.withValues(alpha: 0.85)
                        : color.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

