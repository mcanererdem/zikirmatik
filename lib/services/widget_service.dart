import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:flutter/services.dart';
import 'settings_service.dart';
import 'counter_logic.dart';
import 'secure_storage_service.dart';
import 'supabase_service.dart';
import '../utils/localizations.dart';
import 'dart:async';

class WidgetService {
  static const platform = MethodChannel('com.example.zikirmatik/widget');
  static Timer? _debounceTimer;
  
  static Future<void> updateWidget(int ignoredCounterParam) async {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }
    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await updateWidgetImmediate();
    });
  }

  static Future<void> updateWidgetImmediate() async {
    try {
      final settingsService = SettingsService();
      final today = DateTime.now();

      // Always read the latest values from SettingsService to avoid off-by-one.
      final results = await Future.wait([
        settingsService.getCurrentCount(),
        settingsService.getDailyCount(today),
        settingsService.getTotalCount(),
        settingsService.getStreak(),
        settingsService.getLanguage(),
      ]);
      final currentCounter = results[0] as int;
      final todayCount = results[1] as int;
      final totalCount = results[2] as int;
      final streak = results[3] as int;
      final languageCode = results[4] as String;
      final loc = AppLocalizations(languageCode);

      await Future.wait([
        HomeWidget.saveWidgetData<int>('counter', currentCounter),
        HomeWidget.saveWidgetData<int>('today_count', todayCount),
        HomeWidget.saveWidgetData<int>('total_count', totalCount),
        HomeWidget.saveWidgetData<int>('streak', streak),
        HomeWidget.saveWidgetData<String>('label_today', loc.today),
        HomeWidget.saveWidgetData<String>('label_total', loc.total),
        HomeWidget.saveWidgetData<String>('label_streak', loc.streak),
        HomeWidget.saveWidgetData<String>('label_title', loc.appName),
      ]);

      await HomeWidget.updateWidget(
        name: 'ZikrWidgetProvider',
        androidName: 'ZikrWidgetProvider',
      );
    } catch (_) {}
  }

  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId('group.zikirmatik');
    
    final settingsService = SettingsService();
    final currentCount = await settingsService.getCurrentCount();
    await updateWidgetImmediate();
  }

  static Future<String?> resolveUserId() async {
    return SecureStorageService.instance.readWithMigration(
      secureKey: 'user_id_secure',
      legacyPrefsKey: 'user_id',
    );
  }

  static Future<String>? _userIdFuture;

  /// Local guest id used by totals, trophies, and widget sync.
  /// Created on first read so widget taps before the home screen still land
  /// on `total_zikrs_<userId>`.
  static Future<String> ensureUserId() {
    return _userIdFuture ??= _ensureUserId().catchError((Object error, StackTrace stack) {
      _userIdFuture = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  static Future<String> _ensureUserId() async {
    final savedUserId = await resolveUserId();
    if (savedUserId != null && savedUserId.isNotEmpty) {
      return savedUserId;
    }
    final userId = SupabaseService().generateUserId();
    try {
      await SecureStorageService.instance.write('user_id_secure', userId);
    } catch (e) {
      debugPrint('Could not persist local user id: $e');
    }
    return userId;
  }

  // Sync app counter with widget counter on app start to reflect widget interactions
  static Future<int> syncWidgetCounter() async {
    try {
      final settingsService = SettingsService();
      final userId = await ensureUserId();
      final selectedZikrId = await settingsService.getSelectedZikr();
      return CounterLogic().applyPendingWidgetEvents(
        userId: userId,
        selectedZikrId: selectedZikrId,
      );
    } catch (e) {
      debugPrint('Widget counter sync skipped: $e');
      try {
        return await SettingsService().getCurrentCount();
      } catch (_) {
        return 0;
      }
    }
  }
}
