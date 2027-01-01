import 'package:flutter/material.dart';

import 'app/bible_tracker_app.dart';
import 'services/app_data.dart';
import 'services/notification_service.dart';
import 'services/reading_plan_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Load app data in parallel with the 2-second splash screen
  final initFuture = Future.wait([
    AppData.load().catchError((e) => debugPrint('AppData.load error: $e')),
    ReadingPlanService.init().catchError(
      (e) => debugPrint('ReadingPlanService.init error: $e'),
    ),
  ]);

  // Launch UI immediately so the white splash screen with the icon shows instantly
  runApp(BibleTrackerApp(initFuture: initFuture));

  // Initialize notifications asynchronously in the background after UI is fully visible
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future.delayed(const Duration(seconds: 2), () {
      NotificationService.init();
    });
  });
}
