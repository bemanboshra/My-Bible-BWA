import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../screens/splash_screen.dart';
import '../services/app_data.dart';
import '../services/notification_service.dart';

class BibleTrackerApp extends StatelessWidget {
  final Future<void>? initFuture;

  const BibleTrackerApp({super.key, this.initFuture});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppData.darkModeNotifier,
      builder: (context, dark, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: AppData.copticThemeNotifier,
          builder: (context, isCoptic, _) {
            return ValueListenableBuilder<double>(
              valueListenable: AppData.appFontSizeNotifier,
              builder: (context, textScale, _) {
                final themeData = isCoptic
                    ? ThemeData(
                        fontFamily: kIsWeb ? 'Cairo' : 'Arial',
                        fontFamilyFallback: kIsWeb
                            ? const ['Cairo', 'Amiri', 'ScheherazadeNew']
                            : null,
                        scaffoldBackgroundColor: const Color(0xFF140E0A),
                        appBarTheme: const AppBarTheme(
                          backgroundColor: Color(0x6618100A),
                          elevation: 0,
                          foregroundColor: Color(0xFFFFF7E8),
                          centerTitle: true,
                        ),
                        cardColor: const Color(0x401A1008),
                        colorScheme: ColorScheme.fromSeed(
                          seedColor: const Color(0xFFD4AF37),
                          brightness: Brightness.dark,
                        ),
                      )
                    : ThemeData(
                        fontFamily: kIsWeb ? 'Cairo' : 'Arial',
                        fontFamilyFallback: kIsWeb
                            ? const ['Cairo', 'Amiri', 'ScheherazadeNew']
                            : null,
                        scaffoldBackgroundColor: dark
                            ? const Color(0xFF171A1F)
                            : const Color(0xFFF4EBDD),
                        colorScheme: ColorScheme.fromSeed(
                          seedColor: const Color(0xFF6D4C41),
                          brightness: dark ? Brightness.dark : Brightness.light,
                        ),
                      );

                return MaterialApp(
                  navigatorKey: NotificationService.navigatorKey,
                  debugShowCheckedModeBanner: false,
                  title: 'My Bible\nكتابي المقدس',
                  theme: themeData,
                  builder: (context, child) {
                    final mediaQuery = MediaQuery.of(context);
                    final scaledMedia = mediaQuery.copyWith(
                      textScaler: TextScaler.linear(textScale),
                    );
                    if (kIsWeb && mediaQuery.size.width > 860 && child != null) {
                      const double maxWebWidth = 820;
                      final outerBg = isCoptic
                          ? const Color(0xFF0E0906)
                          : (dark
                                ? const Color(0xFF101317)
                                : const Color(0xFFE7DAC6));
                      return MediaQuery(
                        data: scaledMedia.copyWith(
                          size: Size(maxWebWidth, mediaQuery.size.height),
                        ),
                        child: ColoredBox(
                          color: outerBg,
                          child: Center(
                            child: Container(
                              width: maxWebWidth,
                              decoration: BoxDecoration(
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x44000000),
                                    blurRadius: 28,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: child,
                            ),
                          ),
                        ),
                      );
                    }
                    return MediaQuery(
                      data: scaledMedia,
                      child: child!,
                    );
                  },
                  home: SplashScreen(initFuture: initFuture),
                );
              },
            );
          },
        );
      },
    );
  }
}
