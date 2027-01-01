import 'package:flutter/material.dart';
import '../services/app_data.dart';

class CopticColors {
  static const Color goldAccent = Color(0xFFE5B56A);
  static const Color warmGold = Color(0xFFD4AF37);
  static const Color brightGold = Color(0xFFFFD580);
  static const Color ivoryText = Color(0xFFFFF7E8);
  static const Color subGoldText = Color(0xFFDFBF84);
  static const Color glassBorder = Color(0x99E5B56A);
  static const Color glassBg = Color(0xD6140D07);
  static const Color glassBgDarker = Color(0xE8100804);
}

/// A wrapper widget that paints the cathedral image with subtle vignette
/// when [AppData.copticTheme] is active.
class CopticBackground extends StatelessWidget {
  final Widget child;
  final bool isHomeScreen;

  const CopticBackground({
    super.key,
    required this.child,
    this.isHomeScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppData.copticTheme) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Solid background base matching the image's dominant tone
        const ColoredBox(color: Color(0xFF140E0A)),
        // Cathedral Background Image
        Image.asset(
          'assets/images/coptic_bg.jpg',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
        ),
        // Atmospheric Overlay (Deeper on inner screens, disabled on Home to prevent dimming)
        if (!isHomeScreen)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x8C0B0704), // ~55% dark overlay for inner screens
                  Color(0x780C0805), // ~47% clear focus for reading and lists
                  Color(0x98080502), // ~60% rich bottom vignette
                ],
              ),
            ),
          ),
        // Main Content
        child,
      ],
    );
  }
}

/// High-performance Glassmorphic Container
class CopticGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const CopticGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderColor,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppData.copticTheme) {
      return Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        child: child,
      );
    }

    Widget content = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? CopticColors.glassBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? CopticColors.glassBorder,
          width: 1.2,
        ),
      ),
      child: child,
    );

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: content);
    }

    return content;
  }
}

/// Classical Golden Cross with soft gradient divider lines on both sides
class GoldenCrossDivider extends StatelessWidget {
  final double crossWidth;
  final double crossHeight;
  final double lineWidth;
  final Color color;

  const GoldenCrossDivider({
    super.key,
    this.crossWidth = 14,
    this.crossHeight = 22,
    this.lineWidth = 44,
    this.color = const Color(0xFFE5B56A),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: lineWidth,
          height: 1.2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.0),
                color.withValues(alpha: 0.85),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: crossWidth,
          height: crossHeight,
          child: CustomPaint(painter: LatinCrossPainter(color: color)),
        ),
        const SizedBox(width: 8),
        Container(
          width: lineWidth,
          height: 1.2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.85),
                color.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Classical Latin Cross Widget
class LatinCrossIcon extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const LatinCrossIcon({
    super.key,
    this.width = 14,
    this.height = 20,
    this.color = const Color(0xFFE5B56A),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: LatinCrossPainter(color: color)),
    );
  }
}

class LatinCrossPainter extends CustomPainter {
  final Color color;

  const LatinCrossPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final beamThickness = (size.width * 0.28).clamp(2.0, 5.0);
    final radius = Radius.circular(beamThickness * 0.25);

    // 1. Vertical beam
    final vertLeft = (size.width - beamThickness) / 2;
    final vertRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(vertLeft, 0, beamThickness, size.height),
      radius,
    );
    canvas.drawRRect(vertRect, paint);

    // 2. Horizontal crossbar (positioned at ~30% from the top)
    final barY = (size.height * 0.30) - (beamThickness / 2);
    final horizRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, barY, size.width, beamThickness),
      radius,
    );
    canvas.drawRRect(horizRect, paint);
  }

  @override
  bool shouldRepaint(covariant LatinCrossPainter oldDelegate) =>
      oldDelegate.color != color;
}
