import 'package:flutter/material.dart';

import '../services/app_data.dart';
import 'coptic_glass.dart';

class HomeWidgets {
  static Widget smallButton(
    String title,
    IconData? icon,
    VoidCallback onTap, {
    Widget? customIcon,
  }) {
    final isCoptic = AppData.copticTheme;

    final childContent = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              customIcon ??
                  Icon(
                    icon ?? Icons.star,
                    size: 21,
                    color: isCoptic
                        ? CopticColors.goldAccent
                        : const Color(0xFFFFF0D0),
                  ),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isCoptic
                      ? CopticColors.ivoryText
                      : const Color(0xFFFFF0D0),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isCoptic) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xD6140D07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x99E5B56A), width: 1.1),
          ),
          child: childContent,
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xCC6D4C41),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x66FFF0D0)),
        ),
        child: childContent,
      ),
    );
  }

  static Widget testamentCard(String image, VoidCallback onTap) {
    final isCoptic = AppData.copticTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: isCoptic ? const Color(0x551E140C) : const Color(0xD9D7B47A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCoptic ? const Color(0x88E5B56A) : const Color(0x668B6A3E),
            width: isCoptic ? 1.4 : 1.0,
          ),
          boxShadow: isCoptic
              ? const [
                  BoxShadow(
                    color: Color(0x50000000),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: isCoptic
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      image,
                      fit: BoxFit.cover,
                      cacheWidth: 600,
                      gaplessPlayback: true,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            const Color(0x331E140C),
                            const Color(0x88140D07),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Image.asset(
                  image,
                  fit: BoxFit.cover,
                  cacheWidth: 600,
                  gaplessPlayback: true,
                ),
        ),
      ),
    );
  }
}

class VectorCrossIcon extends StatelessWidget {
  final double size;
  final Color color;

  const VectorCrossIcon({
    super.key,
    this.size = 21,
    this.color = const Color(0xFFFFF0D0),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CrossPainter(color: color)),
    );
  }
}

class _CrossPainter extends CustomPainter {
  final Color color;
  _CrossPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    // Vertical beam
    canvas.drawLine(
      Offset(centerX, size.height * 0.08),
      Offset(centerX, size.height * 0.92),
      paint,
    );

    // Horizontal beam
    final barY = size.height * 0.35;
    canvas.drawLine(
      Offset(size.width * 0.16, barY),
      Offset(size.width * 0.84, barY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CrossPainter oldDelegate) =>
      oldDelegate.color != color;
}
