import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../utils/localizations.dart';
import 'settings_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final SettingsService _settingsService = SettingsService();
  bool _isInitialized = false;

  Future<AppLocalizations> _localizations() async {
    final language = await _settingsService.getLanguage();
    return AppLocalizations(language);
  }

  Future<void> _ensureChannels(AppLocalizations localizations) async {
    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final androidChannel = AndroidNotificationChannel(
      'daily_reminders',
      localizations.translate('notification_daily_channel_name'),
      description: localizations.translate('notification_daily_channel_desc'),
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    await androidImpl?.createNotificationChannel(androidChannel);
    final zikrChannel = AndroidNotificationChannel(
      'zikirmatik_channel',
      localizations.translate('notification_channel_name'),
      description: localizations.translate('notification_channel_desc'),
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );
    await androidImpl?.createNotificationChannel(zikrChannel);
  }

  NotificationDetails _reminderDetails(AppLocalizations localizations) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'zikirmatik_channel',
        localizations.translate('notification_channel_name'),
        channelDescription: localizations.translate('notification_channel_desc'),
        importance: Importance.max,
        priority: Priority.max,
        icon: '@mipmap/ic_launcher',
      ),
    );
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Timezone setup
    tz.initializeTimeZones();
    try {
      final String timezoneName = await FlutterTimezone.getLocalTimezone();
      final location = tz.getLocation(timezoneName);
      tz.setLocalLocation(location);
      debugPrint('Timezone set to: $timezoneName');
    } catch (e) {
      // Eğer cihaz timezone bilgisini vermezse, varsayılan local kalır.
      debugPrint('Failed to set local timezone, using default: $e');
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        // Payload ileride gerektiğinde kullanılabilir
        debugPrint('Bildirim tıklandı: ${response.payload}');
      },
    );
    
    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    // İzinleri kontrol et
    bool? granted = await androidImpl?.requestNotificationsPermission();
    debugPrint('Bildirim izni verildi: $granted');
    
    final localizations = await _localizations();
    await _ensureChannels(localizations);
    debugPrint('Bildirim kanalları oluşturuldu');

    _isInitialized = true;
    debugPrint('Bildirim servisi başlatıldı');
  }

  /// Android 12+ tam saat bildirimleri için exact alarm izni (ayarlar diyaloğundan çağrılır)
  Future<void> requestExactAlarmsPermission() async {
    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestExactAlarmsPermission();
  }

  /// 10 saniye (veya verilen süre) sonra tek bir test bildirimi planlar.
  static const int testScheduledId = 998;
  static const int testInstantId = 997;

  /// Hemen bir test bildirimi gösterir (kanal ve izin testi).
  Future<void> showInstantTestNotification() async {
    try {
      final localizations = await _localizations();
      await _ensureChannels(localizations);
      await _notifications.show(
        testInstantId,
        localizations.translate('notification_test_title'),
        localizations.translate('notification_test_body'),
        _reminderDetails(localizations),
      );
      debugPrint('Anlık test bildirimi gösterildi');
    } catch (e) {
      debugPrint('Anlık test bildirimi hatası: $e');
    }
  }

  Future<void> scheduleTestNotificationInSeconds(int seconds) async {
    try {
      await _notifications.cancel(testScheduledId);
      final localizations = await _localizations();
      await _ensureChannels(localizations);
      final scheduledTime = DateTime.now().add(Duration(seconds: seconds));
      final scheduledTz = tz.TZDateTime.from(scheduledTime, tz.local);
      // inexactAllowWhileIdle: birçok cihazda exact kısıtlı; inexact daha az engellenir (birkaç dakika sapma olabilir)
      await _notifications.zonedSchedule(
        testScheduledId,
        localizations.translate('notification_test_title'),
        localizations.translate('notification_test_scheduled_body').replaceAll('{seconds}', '$seconds'),
        scheduledTz,
        _reminderDetails(localizations),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint('Test bildirimi $seconds saniye sonra planlandı ($scheduledTz)');
    } catch (e) {
      debugPrint('Test bildirimi planlama hatası: $e');
    }
  }

  // Tüm bildirimleri iptal et
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      debugPrint('Bildirimleri iptal etme hatası: $e');
    }
  }

  /// Sadece kullandığımız hatırlatıcı ID'lerini iptal et (sabah 1001–1007, akşam 2001–2007)
  Future<void> cancelReminderNotifications() async {
    try {
      const morningIds = [1001, 1002, 1003, 1004, 1005, 1006, 1007];
      const eveningIds = [2001, 2002, 2003, 2004, 2005, 2006, 2007];
      for (final id in [...morningIds, ...eveningIds]) {
        await _notifications.cancel(id);
      }
    } catch (e) {
      debugPrint('Hatırlatıcı iptal hatası: $e');
    }
  }

  /// Ayarlar diyaloğundan çağrılır: sabah/akşam saatleri ve günlere göre hatırlatıcı planla
  Future<void> scheduleReminderNotifications({
    required List<String> selectedDays,
    required TimeOfDay morningTime,
    required TimeOfDay eveningTime,
    required bool morningEnabled,
    required bool eveningEnabled,
  }) async {
    try {
      await cancelReminderNotifications();
      if (selectedDays.isEmpty) {
        debugPrint('Hatırlatıcı: gün seçilmedi, planlama atlandı');
        return;
      }
      final localizations = await _localizations();
      await _ensureChannels(localizations);
      final details = _reminderDetails(localizations);
      for (String day in selectedDays) {
        final dayIndex = _dayNameToWeekday(day);
        if (morningEnabled) {
          final dt = _nextWeekdayWithTime(DateTime.now(), dayIndex, morningTime.hour, morningTime.minute);
          await _notifications.zonedSchedule(
            1000 + dayIndex,
            localizations.translate('notification_morning_title'),
            localizations.translate('notification_body'),
            tz.TZDateTime.from(dt, tz.local),
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
        if (eveningEnabled) {
          final dt = _nextWeekdayWithTime(DateTime.now(), dayIndex, eveningTime.hour, eveningTime.minute);
          await _notifications.zonedSchedule(
            2000 + dayIndex,
            localizations.translate('notification_evening_title'),
            localizations.translate('notification_body'),
            tz.TZDateTime.from(dt, tz.local),
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
      final pending = await _notifications.pendingNotificationRequests();
      debugPrint('Hatırlatıcı planlandı. Bekleyen: ${pending.length}');
    } catch (e) {
      debugPrint('Hatırlatıcı planlama hatası: $e');
    }
  }

  int _dayNameToWeekday(String day) {
    switch (day) {
      case 'Monday': return DateTime.monday;
      case 'Tuesday': return DateTime.tuesday;
      case 'Wednesday': return DateTime.wednesday;
      case 'Thursday': return DateTime.thursday;
      case 'Friday': return DateTime.friday;
      case 'Saturday': return DateTime.saturday;
      case 'Sunday': return DateTime.sunday;
      default: return DateTime.monday;
    }
  }

  DateTime _nextWeekdayWithTime(DateTime from, int weekday, int hour, int minute) {
    int daysUntil = (weekday - from.weekday + 7) % 7;

    if (daysUntil == 0) {
      final todayCandidate = DateTime(from.year, from.month, from.day, hour, minute);
      if (todayCandidate.isAfter(from)) {
        return todayCandidate;
      } else {
        daysUntil = 7;
      }
    }

    final next = from.add(Duration(days: daysUntil));
    return DateTime(next.year, next.month, next.day, hour, minute);
  }

}
