import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/daily_verses_data.dart';
import '../screens/home_screen.dart';
import 'app_data.dart';
import 'web_notification_helper.dart';

class NotificationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const MethodChannel _tzChannel =
      MethodChannel('bible_tracker/timezone');

  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static bool _timeZoneConfigured = false;
  static bool pendingNavigateToHomeVerse = false;

  static Future<void> _ensureLocalTimeZoneConfigured() async {
    if (_timeZoneConfigured) return;
    try {
      tz.initializeTimeZones();

      // 1. Ask Android natively for exact IANA timezone ID (e.g. "Africa/Cairo")
      try {
        final tzName = await _tzChannel.invokeMethod<String>('getLocalTimeZone');
        if (tzName != null &&
            tzName.isNotEmpty &&
            tz.timeZoneDatabase.locations.containsKey(tzName)) {
          tz.setLocalLocation(tz.getLocation(tzName));
          _timeZoneConfigured = true;
          return;
        }
      } catch (_) {
        // Fallback to Dart offset matching below (e.g. tests or non-Android).
      }

      // 2. Fallback: match DateTime.now() offset and abbreviation in tz database
      final localNow = DateTime.now();
      final localOffset = localNow.timeZoneOffset;
      final abbr = localNow.timeZoneName;

      tz.Location? matched;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        final currentTz = loc.currentTimeZone;
        if (currentTz.offset == localOffset && currentTz.abbreviation == abbr) {
          matched = loc;
          break;
        }
        if (matched == null && currentTz.offset == localOffset) {
          matched = loc;
        }
      }

      if (matched != null) {
        tz.setLocalLocation(matched);
      } else {
        try {
          tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
        } catch (_) {
          tz.setLocalLocation(tz.getLocation('UTC'));
        }
      }
      _timeZoneConfigured = true;
    } catch (e) {
      debugPrint('TimeZone configuration error: $e');
      try {
        tz.setLocalLocation(tz.getLocation('UTC'));
      } catch (_) {}
      _timeZoneConfigured = true;
    }
  }

  static void handleNotificationClick([String? payload]) {
    final nav = navigatorKey.currentState;
    if (nav != null) {
      nav.popUntil((route) => route.isFirst);
      HomeScreen.resetToHomeVerse();
    } else {
      pendingNavigateToHomeVerse = true;
    }
  }

  static Future<void> init() async {
    if (_initialized) return;

    if (kIsWeb) {
      await _ensureLocalTimeZoneConfigured();
      _initialized = true;
      return;
    }

    try {
      await _ensureLocalTimeZoneConfigured();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initSettings =
          InitializationSettings(android: androidSettings);

      await _notificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          handleNotificationClick(details.payload);
        },
      );

      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      try {
        await androidImpl?.requestNotificationsPermission();
      } catch (_) {}

      _initialized = true;

      // Check if the application was launched by tapping on a notification
      try {
        final launchDetails =
            await _notificationsPlugin.getNotificationAppLaunchDetails();
        if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
          handleNotificationClick(launchDetails.notificationResponse?.payload);
        }
      } catch (_) {}

      // Schedule notification if enabled
      if (AppData.dailyVerseNotificationEnabled) {
        await scheduleDailyVerse(
          hour: AppData.dailyVerseNotificationHour,
          minute: AppData.dailyVerseNotificationMinute,
        );
      }
    } catch (e) {
      debugPrint('NotificationService.init error: $e');
    }
  }

  static Future<void> scheduleDailyVerse({
    required int hour,
    required int minute,
    bool requestExactPermissionIfMissing = false,
  }) async {
    if (kIsWeb) {
      // Browser PWAs cannot reliably schedule daily background notifications
      // while closed without a Push server; preserve the user preference safely.
      return;
    }
    try {
      await _ensureLocalTimeZoneConfigured();
      await _notificationsPlugin.cancel(id: 0);

      if (!AppData.dailyVerseNotificationEnabled) return;

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final verse = DailyVersesData.getVerseForDate(scheduledDate);

      final bigTextStyleInformation = BigTextStyleInformation(
        '« ${verse.verse} »\n\n${verse.reference}',
        contentTitle: 'آية اليوم 🕊️',
        summaryText: 'آية اليوم',
      );

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'daily_verse_channel_v2',
        'آية اليوم',
        channelDescription: 'إشعار يومي بآية اليوم من الكتاب المقدس',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap(
            'notification_icon_verse'),
        styleInformation: bigTextStyleInformation,
      );

      final NotificationDetails notificationDetails =
          NotificationDetails(android: androidDetails);

      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (requestExactPermissionIfMissing) {
        try {
          await androidImpl?.requestNotificationsPermission();
        } catch (_) {}
      }

      var canExact = false;
      try {
        canExact =
            await androidImpl?.canScheduleExactNotifications() ?? false;
        if (!canExact && requestExactPermissionIfMissing) {
          canExact =
              await androidImpl?.requestExactAlarmsPermission() ?? false;
        }
      } catch (_) {}

      final preferredMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      try {
        await _notificationsPlugin.zonedSchedule(
          id: 0,
          title: 'آية اليوم 🕊️',
          body: '« ${verse.verse} »\n\n${verse.reference}',
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: preferredMode,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'daily_verse',
        );
      } catch (_) {
        // Safe fallback if exact alarm is restricted on device
        try {
          await _notificationsPlugin.zonedSchedule(
            id: 0,
            title: 'آية اليوم 🕊️',
            body: '« ${verse.verse} »\n\n${verse.reference}',
            scheduledDate: scheduledDate,
            notificationDetails: notificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: 'daily_verse',
          );
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('scheduleDailyVerse error: $e');
    }
  }

  static Future<void> cancelDailyVerse() async {
    if (kIsWeb) return;
    try {
      await _notificationsPlugin.cancel(id: 0);
    } catch (e) {
      debugPrint('cancelDailyVerse error: $e');
    }
  }

  /// Sends a test notification. Returns a localized status message.
  static Future<String> showTestNotification() async {
    final verse = DailyVersesData.getVerseForToday();

    if (kIsWeb) {
      final result = await showWebNotification(
        title: 'آية اليوم 🕊️',
        body: '« ${verse.verse} »\n\n${verse.reference}',
      );
      if (result == 'shown') {
        return 'تم إرسال إشعار تجريبي للمتصفح 🕊️';
      }
      if (result == 'denied') {
        return 'تم رفض إذن الإشعارات من المتصفح. يمكنك تفعيله من إعدادات الموقع.';
      }
      return 'المتصفح الحالي لا يدعم إشعارات الويب المباشرة.';
    }

    final bigTextStyleInformation = BigTextStyleInformation(
      '« ${verse.verse} »\n\n${verse.reference}',
      contentTitle: 'آية اليوم 🕊️',
      summaryText: 'آية اليوم',
    );

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'daily_verse_channel_v2',
      'آية اليوم',
      channelDescription: 'إشعار يومي بآية اليوم من الكتاب المقدس',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      largeIcon:
          const DrawableResourceAndroidBitmap('notification_icon_verse'),
      styleInformation: bigTextStyleInformation,
    );

    final NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      id: 999,
      title: 'آية اليوم 🕊️',
      body: '« ${verse.verse} »\n\n${verse.reference}',
      notificationDetails: notificationDetails,
      payload: 'daily_verse',
    );
    return 'تم إرسال إشعار تجريبي للموبايل 🕊️';
  }
}
