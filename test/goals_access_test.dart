import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/models/goal_model.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/screens/settings_screen.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/widgets/goal_dialog.dart';

const _languages = [
  'tr',
  'en',
  'ar',
  'id',
  'ur',
  'bn',
  'ms',
  'fa',
  'fr',
  'zh',
  'ja',
  'ru',
  'de',
  'sw',
  'ha',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
    });
    await DynamicLocalizationHelper.setLanguage('en');
  });

  test('goal labels stay complete in all 15 in-app languages', () {
    expect(AppLocalizations('tr').goals, 'Hedefler');
    expect(AppLocalizations('tr').dailyGoal, 'Günlük Hedef');
    expect(AppLocalizations('tr').weeklyGoal, 'Haftalık Hedef');
    expect(AppLocalizations('tr').monthlyGoal, 'Aylık Hedef');
    expect(AppLocalizations('en').goals, 'Goals');
    expect(AppLocalizations('en').dailyGoal, 'Daily Goal');
    expect(AppLocalizations('en').weeklyGoal, 'Weekly Goal');
    expect(AppLocalizations('en').monthlyGoal, 'Monthly Goal');

    for (final language in _languages) {
      final localizations = AppLocalizations(language);
      for (final key in ['goals', 'dailyGoal', 'weeklyGoal', 'monthlyGoal', 'setGoal', 'feature_goals']) {
        final value = localizations.translate(key);
        expect(value, isNot(equals(key)), reason: '$language $key');
        expect(value.trim(), isNotEmpty, reason: '$language $key');
      }
    }
  });

  test('upsertActiveGoal replaces the open goal of the same type', () {
    final daily = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 100,
      startDate: DateTime.now(),
      currentProgress: 12,
      zikrId: '1',
    );
    final weekly = Goal(
      id: 'weekly-1',
      type: 'weekly',
      targetCount: 500,
      startDate: DateTime.now(),
      zikrId: '1',
    );
    final updatedDaily = daily.copyWith(targetCount: 200);
    final next = upsertActiveGoal([daily, weekly], updatedDaily);
    expect(next, hasLength(2));
    expect(next.singleWhere((goal) => goal.type == 'daily').targetCount, 200);
    expect(next.singleWhere((goal) => goal.type == 'weekly').id, 'weekly-1');
  });

  testWidgets('settings goals entry opens daily, weekly, and monthly goals',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          currentUserId: 'user_test',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('settings-goals-entry')), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Daily, Weekly, Monthly Goals'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-goals-entry')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(GoalDialog), findsOneWidget);
    expect(find.text('Daily Goal'), findsOneWidget);
    expect(find.text('Weekly Goal'), findsOneWidget);
    expect(find.text('Monthly Goal'), findsOneWidget);
    expect(find.text('Set Goal'), findsOneWidget);
  });

  testWidgets('Turkish settings goals entry opens the goals dialog', (tester) async {
    SharedPreferences.setMockInitialValues({
      'language_code': 'tr',
      'language': 'tr',
    });
    await DynamicLocalizationHelper.setLanguage('tr');

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('tr'),
          currentUserId: 'user_test',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Hedefler'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-goals-entry')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(GoalDialog), findsOneWidget);
    expect(find.text('Günlük Hedef'), findsOneWidget);
    expect(find.text('Haftalık Hedef'), findsOneWidget);
    expect(find.text('Aylık Hedef'), findsOneWidget);
  });
}
