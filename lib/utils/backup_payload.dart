import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/goal_model.dart';
import '../models/zikr_model.dart';
import '../services/settings_service.dart';
import 'app_version.dart';
import 'zikr_count_limit.dart';

/// Builds and restores the JSON backup used by Import/Export.
class BackupPayload {
  static const int maxCustomZikrs = 200;
  static const int maxGoals = 30;
  static const int maxCount = 100000000;

  static Future<Map<String, dynamic>> build({
    required String userId,
    SharedPreferences? prefs,
    SettingsService? settings,
  }) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    final settingsService = settings ?? SettingsService();
    final now = DateTime.now();

    final customZikrs = await settingsService.getCustomZikrs();
    final goals = await settingsService.getGoals();
    final selectedZikr = await settingsService.getSelectedZikr();
    final weeklyCount = await settingsService.getWeeklyCount();
    final monthlyCount = await settingsService.getMonthlyCount();
    final streakCount = await settingsService.getStreak();
    final goalStreaks = await settingsService.getGoalStreaks();

    final zikrCounts = <String, int>{};
    for (final key in store.getKeys()) {
      if (!key.startsWith('zikr_count_')) continue;
      zikrCounts[key] = store.getInt(key) ?? 0;
    }

    final payload = {
      'userId': userId,
      'exportDate': now.toIso8601String(),
      'appVersion': await currentAppVersion(),
      'data': {
        'zikirCounts': {
          'total_zikrs': store.getInt('total_zikrs_$userId') ?? 0,
          'current_count': store.getInt('current_count') ?? 0,
          'last_zikr_date': store.getString('last_zikr_date_$userId'),
          'weekly_count': weeklyCount,
          'weekly_key': SettingsService.weekStartKey(now),
          'monthly_count': monthlyCount,
          'monthly_key': SettingsService.monthKey(now),
          'zikr_counts': zikrCounts,
        },
        'customZikrs': customZikrs.map((zikr) => zikr.toJson()).toList(),
        'goals': goals.map((goal) => goal.toJson()).toList(),
        'selectedZikr': selectedZikr,
        'streaks': {
          'streak_count': streakCount,
          'last_activity_date': store.getString('last_activity_date'),
          ...goalStreaks,
        },
        'achievements': {
          'bronze_kupa_unlocked':
              store.getBool('bronze_kupa_unlocked_$userId') ?? false,
          'silver_kupa_unlocked':
              store.getBool('silver_kupa_unlocked_$userId') ?? false,
          'gold_kupa_unlocked':
              store.getBool('gold_kupa_unlocked_$userId') ?? false,
          'diamond_kupa_unlocked':
              store.getBool('diamond_kupa_unlocked_$userId') ?? false,
          'platinum_kupa_unlocked':
              store.getBool('platinum_kupa_unlocked_$userId') ?? false,
        },
        'settings': {
          'theme': store.getString('theme_id') ?? store.getString('theme') ?? 'calm',
          'language':
              store.getString('language_code') ?? store.getString('language') ?? 'tr',
          'vibration': store.getBool('vibration_enabled') ??
              store.getBool('vibration') ??
              false,
          'sound': store.getBool('sound_enabled') ?? store.getBool('sound') ?? true,
          'confetti':
              store.getBool('confetti_enabled') ?? store.getBool('confetti') ?? true,
          'reminder': store.getBool('reminder_enabled') ?? false,
          'tts': store.getBool('tts_enabled') ?? false,
        },
      },
    };

    final payloadString = jsonEncode(payload);
    return {
      ...payload,
      'checksum': sha256.convert(utf8.encode(payloadString)).toString(),
    };
  }

  static List<Future<bool>> restoreWrites({
    required SharedPreferences prefs,
    required String userId,
    required Map<String, dynamic> data,
    required bool Function(dynamic value, {bool fallback}) safeBool,
    required int Function(dynamic value, {int max}) safeInt,
    required String Function(dynamic value, {required String fallback, int maxLen})
        safeString,
  }) {
    final zikirCounts = Map<String, dynamic>.from(data['zikirCounts'] as Map);
    final achievements = Map<String, dynamic>.from(data['achievements'] as Map);
    final settings = Map<String, dynamic>.from(data['settings'] as Map);

    final writes = <Future<bool>>[
      prefs.setInt(
        'total_zikrs_$userId',
        safeInt(zikirCounts['total_zikrs'], max: maxCount),
      ),
      prefs.setInt(
        'current_count',
        safeInt(zikirCounts['current_count'], max: maxCount),
      ),
      prefs.setBool(
        'bronze_kupa_unlocked_$userId',
        safeBool(achievements['bronze_kupa_unlocked']),
      ),
      prefs.setBool(
        'silver_kupa_unlocked_$userId',
        safeBool(achievements['silver_kupa_unlocked']),
      ),
      prefs.setBool(
        'gold_kupa_unlocked_$userId',
        safeBool(achievements['gold_kupa_unlocked']),
      ),
      prefs.setBool(
        'diamond_kupa_unlocked_$userId',
        safeBool(achievements['diamond_kupa_unlocked']),
      ),
      prefs.setBool(
        'platinum_kupa_unlocked_$userId',
        safeBool(achievements['platinum_kupa_unlocked']),
      ),
      prefs.setString(
        'theme_id',
        safeString(settings['theme'], fallback: 'calm', maxLen: 40),
      ),
      prefs.setString(
        'language_code',
        safeString(settings['language'], fallback: 'tr', maxLen: 10),
      ),
      prefs.setBool(
        'vibration_enabled',
        safeBool(settings['vibration'], fallback: false),
      ),
      prefs.setBool(
        'sound_enabled',
        safeBool(settings['sound'], fallback: true),
      ),
      prefs.setBool(
        'confetti_enabled',
        safeBool(settings['confetti'], fallback: true),
      ),
      prefs.setBool('reminder_enabled', safeBool(settings['reminder'])),
      prefs.setBool('tts_enabled', safeBool(settings['tts'])),
    ];

    final lastDate = zikirCounts['last_zikr_date']?.toString();
    if (lastDate != null && lastDate.isNotEmpty) {
      writes.add(prefs.setString('last_zikr_date_$userId', lastDate));
    }

    if (zikirCounts.containsKey('weekly_count')) {
      final weeklyKey = safeString(
        zikirCounts['weekly_key'],
        fallback: SettingsService.weekStartKey(DateTime.now()),
        maxLen: 40,
      );
      writes.add(
        prefs.setInt(weeklyKey, safeInt(zikirCounts['weekly_count'], max: maxCount)),
      );
    }
    if (zikirCounts.containsKey('monthly_count')) {
      final monthlyKey = safeString(
        zikirCounts['monthly_key'],
        fallback: SettingsService.monthKey(DateTime.now()),
        maxLen: 40,
      );
      writes.add(
        prefs.setInt(
          monthlyKey,
          safeInt(zikirCounts['monthly_count'], max: maxCount),
        ),
      );
    }

    final rawZikrCounts = zikirCounts['zikr_counts'];
    if (rawZikrCounts is Map) {
      rawZikrCounts.forEach((key, value) {
        final name = key.toString();
        if (!name.startsWith('zikr_count_') || name.length > 80) return;
        writes.add(prefs.setInt(name, safeInt(value, max: maxCount)));
      });
    }

    if (data.containsKey('selectedZikr')) {
      final selected = data['selectedZikr']?.toString().trim() ?? '';
      if (selected.isNotEmpty && selected.length <= 40) {
        writes.add(prefs.setString('selected_zikr', selected));
      }
    }

    final customZikrs = _customZikrsFrom(data['customZikrs']);
    if (customZikrs != null) {
      writes.add(
        prefs.setStringList(
          'custom_zikrs',
          customZikrs.map((zikr) => jsonEncode(zikr.toJson())).toList(),
        ),
      );
    }

    final goals = _goalsFrom(data['goals']);
    if (goals != null) {
      writes.add(
        prefs.setStringList(
          'goals',
          goals.map((goal) => jsonEncode(goal.toJson())).toList(),
        ),
      );
    }

    final streaks = data['streaks'];
    if (streaks is Map) {
      writes.add(
        prefs.setInt(
          'streak_count',
          safeInt(streaks['streak_count'], max: 100000),
        ),
      );
      final lastActivity = streaks['last_activity_date']?.toString().trim() ?? '';
      if (lastActivity.isNotEmpty && lastActivity.length <= 32) {
        writes.add(prefs.setString('last_activity_date', lastActivity));
      }
      for (final key in const [
        'daily',
        'weekly',
        'monthly',
        'daily_best',
        'weekly_best',
        'monthly_best',
      ]) {
        if (!streaks.containsKey(key)) continue;
        final prefKey = key.endsWith('_best')
            ? 'trophy_best_${key.substring(0, key.length - 5)}'
            : 'trophy_streak_$key';
        writes.add(prefs.setInt(prefKey, safeInt(streaks[key], max: 100000)));
      }
    }

    return writes;
  }

  static List<ZikrModel>? _customZikrsFrom(dynamic raw) {
    if (raw is! List) return null;
    final zikrs = <ZikrModel>[];
    for (final item in raw.take(maxCustomZikrs)) {
      if (item is! Map) continue;
      try {
        final json = Map<String, dynamic>.from(item);
        final id = json['id']?.toString().trim() ?? '';
        if (id.isEmpty || id.length > 40) continue;
        final zikr = ZikrModel.fromJson({
          'id': id,
          'nameAr': _clip(json['nameAr'], 80),
          'nameTr': _clip(json['nameTr'], 80),
          'nameEn': _clip(json['nameEn'], 80),
          'localizedNames': json['localizedNames'] is Map
              ? Map<String, dynamic>.from(
                  (json['localizedNames'] as Map).map(
                    (key, value) => MapEntry(key.toString(), value.toString()),
                  ),
                )
              : <String, dynamic>{},
          'defaultCount': ZikrCountLimit.clamp(
            json['defaultCount'] is int
                ? json['defaultCount'] as int
                : int.tryParse('${json['defaultCount']}') ?? 33,
          ),
        });
        zikrs.add(zikr.copyWith(isCustom: true));
      } catch (_) {}
    }
    return zikrs;
  }

  static List<Goal>? _goalsFrom(dynamic raw) {
    if (raw is! List) return null;
    final goals = <Goal>[];
    for (final item in raw.take(maxGoals)) {
      if (item is! Map) continue;
      try {
        final json = Map<String, dynamic>.from(item);
        final type = json['type']?.toString();
        if (type != 'daily' && type != 'weekly' && type != 'monthly') continue;
        final id = json['id']?.toString().trim() ?? '';
        if (id.isEmpty || id.length > 40) continue;
        goals.add(Goal.fromJson({
          ...json,
          'id': id,
          'type': type,
          'targetCount': (json['targetCount'] is int
                  ? json['targetCount'] as int
                  : int.tryParse('${json['targetCount']}') ?? 0)
              .clamp(1, 999999),
          'currentProgress': (json['currentProgress'] is int
                  ? json['currentProgress'] as int
                  : int.tryParse('${json['currentProgress']}') ?? 0)
              .clamp(0, maxCount),
        }));
      } catch (_) {}
    }
    return goals;
  }

  static String _clip(dynamic value, int maxLen) {
    final text = value?.toString() ?? '';
    if (text.length <= maxLen) return text;
    return text.substring(0, maxLen);
  }
}
