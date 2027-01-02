import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/models/goal_model.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/models/zikr_model.dart';
import 'package:zikirmatik_app/services/counter_logic.dart';
import 'package:zikirmatik_app/services/settings_service.dart';
import 'package:zikirmatik_app/utils/backup_payload.dart';
import 'package:zikirmatik_app/utils/custom_dhikr_deletion.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/edited_zikr_names.dart';
import 'package:zikirmatik_app/utils/language_utils.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/widgets/edit_zikr_dialog.dart';
import 'package:zikirmatik_app/widgets/goal_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await DynamicLocalizationHelper.setLanguage('en');
  });

  test('deleting the active custom dhikr resets the session count and saves the fallback id',
      () async {
    final custom = ZikrModel(
      id: '1798900399777',
      nameAr: 'تجربة',
      nameTr: 'Deneme',
      nameEn: 'Deneme',
      defaultCount: 10,
      isCustom: true,
    );
    SharedPreferences.setMockInitialValues({
      'current_count': 2,
      'selected_zikr': custom.id,
      'custom_zikrs': [jsonEncode(custom.toJson())],
    });

    await CustomDhikrDeletion.persist(
      remainingCustom: const [],
      deletedWasSelected: true,
      fallbackId: '1',
    );

    final settings = SettingsService();
    expect(await settings.getCurrentCount(), 0);
    expect(await settings.getSelectedZikr(), '1');
    expect(await settings.getCustomZikrs(), isEmpty);
  });

  test('a tap updates daily and weekly goal progress with one goals save', () async {
    final daily = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 999999,
      startDate: DateTime.now(),
      currentProgress: 67,
      zikrId: '1',
    );
    final weekly = Goal(
      id: 'weekly-1',
      type: 'weekly',
      targetCount: 500,
      startDate: DateTime.now(),
      currentProgress: 9,
      zikrId: '6',
    );
    SharedPreferences.setMockInitialValues({
      'goals': [jsonEncode(daily.toJson()), jsonEncode(weekly.toJson())],
    });

    final result = await CounterLogic().updateGoalProgress([daily, weekly], '1');
    final updated = result['goals'] as List<Goal>;
    expect(updated.singleWhere((goal) => goal.type == 'daily').currentProgress, 68);
    expect(updated.singleWhere((goal) => goal.type == 'weekly').currentProgress, 10);

    final stored = await SettingsService().getGoals();
    expect(stored.singleWhere((goal) => goal.type == 'daily').currentProgress, 68);
    expect(stored.singleWhere((goal) => goal.type == 'weekly').currentProgress, 10);

    final source = File('lib/services/counter_logic.dart').readAsStringSync();
    final bodyStart = source.indexOf('Future<Map<String, dynamic>> _updateGoalProgressUnlocked');
    final body = source.substring(bodyStart, source.indexOf('Future<void> resetCounter'));
    expect(body.contains('await _settingsService.saveGoals(updatedGoals);'), isTrue);
    expect(body.contains('Future.wait(applicableGoals.map'), isFalse);
  });

  test('backup payload includes custom dhikrs, goals, selected dhikr, totals, counts, and streaks',
      () async {
    final custom = ZikrModel(
      id: 'custom-1',
      nameAr: 'ذكر',
      nameTr: 'Deneme',
      nameEn: 'Trial',
      defaultCount: 10,
      isCustom: true,
    );
    final goal = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 100,
      startDate: DateTime(2027, 1, 2),
      currentProgress: 12,
      zikrId: '1',
    );
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'custom_zikrs': [jsonEncode(custom.toJson())],
      'goals': [jsonEncode(goal.toJson())],
      'selected_zikr': 'custom-1',
      SettingsService.weekStartKey(now): 44,
      SettingsService.monthKey(now): 88,
      'zikr_count_1_daily': 7,
      'streak_count': 3,
      'last_activity_date': '2027-01-02',
      'trophy_streak_daily': 2,
    });

    final exportData = await BackupPayload.build(userId: 'user_test');
    final data = exportData['data'] as Map<String, dynamic>;
    expect((data['customZikrs'] as List).single['id'], 'custom-1');
    expect((data['goals'] as List).single['id'], 'daily-1');
    expect(data['selectedZikr'], 'custom-1');
    expect(data['zikirCounts']['weekly_count'], 44);
    expect(data['zikirCounts']['monthly_count'], 88);
    expect(data['zikirCounts']['zikr_counts']['zikr_count_1_daily'], 7);
    expect(data['streaks']['streak_count'], 3);
    expect(data['streaks']['last_activity_date'], '2027-01-02');
    expect(data['streaks']['daily'], 2);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await Future.wait(
      BackupPayload.restoreWrites(
        prefs: prefs,
        userId: 'user_test',
        data: Map<String, dynamic>.from(data),
        safeBool: (value, {fallback = false}) => value is bool ? value : fallback,
        safeInt: (value, {max = 2147483647}) {
          final parsed = value is int ? value : int.tryParse('$value') ?? 0;
          if (parsed < 0) return 0;
          if (parsed > max) return max;
          return parsed;
        },
        safeString: (value, {required fallback, maxLen = 255}) {
          final text = value?.toString().trim() ?? '';
          if (text.isEmpty) return fallback;
          return text.length > maxLen ? text.substring(0, maxLen) : text;
        },
      ),
    );

    expect((await SettingsService().getCustomZikrs()).single.id, 'custom-1');
    expect((await SettingsService().getGoals()).single.currentProgress, 12);
    expect(await SettingsService().getSelectedZikr(), 'custom-1');
    expect(await SettingsService().getWeeklyCount(), 44);
    expect(await SettingsService().getMonthlyCount(), 88);
    expect(await SettingsService().getZikrCount('1', 'daily'), 7);
    expect(await SettingsService().getStreak(), 3);
  });

  test('missing vibration key exports and imports as off', () async {
    SharedPreferences.setMockInitialValues({});
    final exportData = await BackupPayload.build(userId: 'user_test');
    expect(exportData['data']['settings']['vibration'], isFalse);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await Future.wait(
      BackupPayload.restoreWrites(
        prefs: prefs,
        userId: 'user_test',
        data: {
          'zikirCounts': {'total_zikrs': 0, 'current_count': 0},
          'achievements': {},
          'settings': {},
        },
        safeBool: (value, {fallback = false}) => value is bool ? value : fallback,
        safeInt: (value, {max = 2147483647}) => 0,
        safeString: (value, {required fallback, maxLen = 255}) => fallback,
      ),
    );
    expect(prefs.getBool('vibration_enabled'), isFalse);
    expect(await SettingsService().getVibration(), isFalse);
  });

  test('Turkish edit keeps the stored English name', () {
    final edited = EditedZikrNames.apply(
      zikr: DefaultZikrs.zikrs.first,
      language: 'tr',
      primary: 'Sübhanallah',
      secondary: 'سُبْحَانَ اللّٰهِ',
      defaultCount: 34,
    );
    expect(edited.nameTr, 'Sübhanallah');
    expect(edited.nameEn, 'Subhanallah');
    expect(edited.defaultCount, 34);
  });

  testWidgets('Turkish edit dialog keeps Subhanallah as the English name', (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await DynamicLocalizationHelper.setLanguage('tr');

    ZikrModel? updated;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditZikrDialog(
            zikr: DefaultZikrs.zikrs.first,
            themeConfig: AppThemes.getTheme('calm'),
            localizations: AppLocalizations('tr'),
            currentLanguage: 'tr',
            onZikrUpdated: (zikr) => updated = zikr,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(0), 'Sübhanallah');
    await tester.enterText(find.byType(TextField).at(2), '34');
    await tester.tap(find.text('Kaydet'));
    await tester.pump();

    expect(updated, isNotNull);
    expect(updated!.nameEn, 'Subhanallah');
    expect(find.text('Zikir güncellendi.'), findsOneWidget);
  });

  testWidgets('empty or zero goal save shows an error and keeps the dialog open',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Goal? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoalDialog(
            themeConfig: AppThemes.getTheme('calm'),
            localizations: AppLocalizations('en'),
            currentGoals: const [],
            availableZikrs: DefaultZikrs.zikrs,
            currentLanguage: 'en',
            onGoalSet: (goal) => saved = goal,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(saved, isNull);
    expect(find.text('Enter a target of at least 1.'), findsOneWidget);
    expect(find.byType(GoalDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(saved, isNull);
    expect(find.text('Enter a target of at least 1.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  test('RTL languages already in the app mirror layout direction', () {
    expect(textDirectionForLanguage('ar'), TextDirection.rtl);
    expect(textDirectionForLanguage('ur'), TextDirection.rtl);
    expect(textDirectionForLanguage('fa'), TextDirection.rtl);
    expect(textDirectionForLanguage('tr'), TextDirection.ltr);
    expect(textDirectionForLanguage('en'), TextDirection.ltr);

    final source = File('lib/main.dart').readAsStringSync();
    expect(source.contains('textDirectionForLanguage(_currentLanguage)'), isTrue);
  });

  test('locked Daily Warrior copy does not claim the 1000 dhikr is already done', () {
    expect(
      AppLocalizations('en').dailyWarriorDescription,
      isNot(contains('You completed')),
    );
    expect(
      AppLocalizations('tr').dailyWarriorDescription,
      isNot(contains('yaptınız')),
    );
    expect(AppLocalizations('en').dailyWarriorDescription, 'Reach 1000 dhikr today.');
  });

  test('Turkish required-fields copy uses diacritics', () {
    final source = File('lib/widgets/edit_zikr_dialog.dart').readAsStringSync();
    expect(source.contains('Lütfen gerekli alanları doldurun.'), isTrue);
    expect(source.contains('Lutfen gerekli alanlari doldurun.'), isFalse);
  });
}
