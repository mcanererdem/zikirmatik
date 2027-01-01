import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'services/settings_service.dart';
import 'services/notification_service.dart';
import 'services/widget_service.dart';
import 'services/counter_logic.dart';
import 'screens/home_page.dart';
import 'screens/splash_screen.dart';
import 'ui/launch_brand.dart';
import 'utils/localizations.dart';
import 'utils/dynamic_localization_helper.dart';
import 'utils/initial_language.dart';

@pragma('vm:entry-point')
void backgroundCallback(Uri? uri) async {
  final settingsService = SettingsService();
  final counterLogic = CounterLogic();

  // Handle different widget button actions by host/path
  if (uri?.host == 'increment' || uri?.path == '/increment') {
    final counter = await settingsService.getCurrentCount();
    final selectedZikrId = await settingsService.getSelectedZikr();
    final userId = await WidgetService.resolveUserId();
    await counterLogic.incrementCounter(
      counter + 1,
      selectedZikrId,
      userId: userId,
    );
    await counterLogic.updateGoalProgress(
      await settingsService.getGoals(),
      selectedZikrId,
    );
    return;
  }

  if (uri?.host == 'decrement' || uri?.path == '/decrement') {
    var counter = await settingsService.getCurrentCount();
    if (counter > 0) counter--;
    await settingsService.saveCurrentCount(counter);
    await WidgetService.updateWidget(counter);
    return;
  }

  if (uri?.host == 'reset' || uri?.path == '/reset') {
    await counterLogic.resetCounter();
    return;
  }
}

void main() {
  // Zone uyumsuzluğunu önlemek için binding ve runApp aynı zone içinde olmalı.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // allowRuntimeFetching = false: Do not fetch fonts from web, use embedded assets.
    GoogleFonts.config.allowRuntimeFetching = false;

    HomeWidget.registerInteractivityCallback(backgroundCallback);

  tz.initializeTimeZones();
  try {
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));
  } catch (_) {}

  final notificationService = NotificationService();
  final settingsService = SettingsService();

  // Dynamic localization helper'ı başlat
  await DynamicLocalizationHelper.initialize();

  // Status bar ayarları
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // İlk açılışta dil kontrolü ve ayarlama
  final prefs = await SharedPreferences.getInstance();
  final storedLanguage =
      prefs.getString('language_code') ?? prefs.getString('language');

  // Dil hiç kaydedilmemişse (ilk açılış), cihaz diline göre ayarla.
  // Desteklenmeyen diller İngilizceye düşer; İngilizce birincil mağaza dilidir.
  if (storedLanguage == null || storedLanguage.trim().isEmpty) {
    final deviceLang =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final initialLanguage = resolveInitialLanguage(deviceLang);
    await settingsService.saveLanguage(initialLanguage);
    await DynamicLocalizationHelper.setLanguage(initialLanguage);
  } else {
    await DynamicLocalizationHelper.setLanguage(storedLanguage.trim());
  }

  final resolvedLanguage = await settingsService.getLanguage();
  final resolvedThemeMode = await settingsService.getThemeMode();
  var resolvedVersion = '';
  try {
    resolvedVersion = (await PackageInfo.fromPlatform()).version;
  } catch (_) {}

  // Run the app immediately to avoid delaying the first frame.
  runApp(MyApp(
    initialLanguage: resolvedLanguage,
    initialThemeMode: resolvedThemeMode,
    initialVersion: resolvedVersion,
  ));

  // Non-critical startup tasks run in background to reduce first-frame delay.
  unawaited(_postLaunchNotificationSetup(notificationService, settingsService));
  }, (error, stack) {
    final msg = error.toString();
    if (msg.contains('Failed to load font') ||
        msg.contains('fonts.gstatic.com') ||
        msg.contains('hostname') ||
        msg.contains('was not found in the application assets') ||
        msg.contains('GoogleFonts.config')) {
      debugPrint('Font yükleme atlandı: $error');
      return;
    }
    throw error;
  });
}

Future<void> _postLaunchNotificationSetup(
  NotificationService notificationService,
  SettingsService settingsService,
) async {
  try {
    await notificationService.initialize();
    final remEnabled = await settingsService.getReminderEnabled();
    if (remEnabled) {
      final days = await settingsService.getNotificationDays();
      final morningTime = await settingsService.getMorningNotificationTime();
      final eveningTime = await settingsService.getEveningNotificationTime();
      final morningOn = await settingsService.getMorningNotificationEnabled();
      final eveningOn = await settingsService.getEveningNotificationEnabled();
      if (days.isNotEmpty) {
        await notificationService.requestExactAlarmsPermission();
        await notificationService.scheduleReminderNotifications(
          selectedDays: days,
          morningTime: morningTime,
          eveningTime: eveningTime,
          morningEnabled: morningOn,
          eveningEnabled: eveningOn,
        );
      }
    } else {
      await notificationService.cancelReminderNotifications();
    }
  } catch (e) {
    debugPrint('Post-launch notification setup: $e');
  }
}

class MyApp extends StatefulWidget {
  final String initialLanguage;
  final String initialThemeMode;
  final String initialVersion;

  const MyApp({
    super.key,
    required this.initialLanguage,
    required this.initialThemeMode,
    required this.initialVersion,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

ThemeMode _themeModeFromName(String mode) {
  if (mode == 'light') return ThemeMode.light;
  if (mode == 'dark') return ThemeMode.dark;
  return ThemeMode.system;
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;
  late String _currentLanguage;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _themeMode = _themeModeFromName(widget.initialThemeMode);
    _currentLanguage = widget.initialLanguage;
    _syncWidgetCounter();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(LaunchBrand.hold);
      if (mounted) setState(() => _showSplash = false);
    });
  }

  // Sync app counter with widget counter on app start to reflect widget interactions
  Future<void> _syncWidgetCounter() async {
    try {
      await WidgetService.syncWidgetCounter();
    } catch (_) {}
  }

  Future<void> _rescheduleRemindersForLanguage() async {
    try {
      final settingsService = SettingsService();
      final remEnabled = await settingsService.getReminderEnabled();
      if (!remEnabled) return;
      final days = await settingsService.getNotificationDays();
      if (days.isEmpty) return;
      final notificationService = NotificationService();
      await notificationService.scheduleReminderNotifications(
        selectedDays: days,
        morningTime: await settingsService.getMorningNotificationTime(),
        eveningTime: await settingsService.getEveningNotificationTime(),
        morningEnabled: await settingsService.getMorningNotificationEnabled(),
        eveningEnabled: await settingsService.getEveningNotificationEnabled(),
      );
    } catch (e) {
      debugPrint('Reminder reschedule after language change: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(_currentLanguage);
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: localizations.appName,
      locale: Locale(_currentLanguage),
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.notoSansTextTheme(),
        // Ekranlar kendi tema rengini Scaffold.backgroundColor ile ayarlıyor;
        // varsayılan beyaz burada kalırsa sayfa geçiş animasyonu sırasında
        // kısa bir beyaz patlama (flash) oluyordu.
        scaffoldBackgroundColor: LaunchBrand.background,
        canvasColor: LaunchBrand.background,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.notoSansTextTheme(),
        scaffoldBackgroundColor: LaunchBrand.background,
        canvasColor: LaunchBrand.background,
      ),
      themeMode: _themeMode,
      home: _showSplash
          ? SplashScreen(
              localizations: localizations,
              version: widget.initialVersion,
            )
          : HomePage(
              onThemeModeChanged: (mode) {
                setState(() => _themeMode = mode);
              },
              onLanguageChanged: (language) {
                setState(() {
                  _currentLanguage = language;
                });
                DynamicLocalizationHelper.setLanguage(language);
                _rescheduleRemindersForLanguage();
              },
            ),
    );
  }
}
