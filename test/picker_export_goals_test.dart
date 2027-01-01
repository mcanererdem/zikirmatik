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
import 'package:zikirmatik_app/ui/calm_style.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/export_display_name.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/widgets/goal_dialog.dart';
import 'package:zikirmatik_app/widgets/success_dialog.dart';
import 'package:zikirmatik_app/widgets/zikr_selection_dialog.dart';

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

  test('export toast shows the file name instead of the full path', () {
    expect(
      exportDisplayName(
        '/storage/emulated/0/Download/statistics_1700000000000.json',
      ),
      'statistics_1700000000000.json',
    );
    expect(exportDisplayName('statistics.json'), 'statistics.json');
  });

  test('goalForType keeps the written target after the goal is completed', () {
    final completed = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 100,
      startDate: DateTime.now(),
      currentProgress: 100,
      isCompleted: true,
      completedDate: DateTime.now(),
    );
    expect(goalForType([completed], 'daily')?.targetCount, 100);
    expect(goalForType([completed], 'weekly'), isNull);
  });

  test('daily goal progress counts a tap on a different dhikr', () async {
    final goal = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 100,
      startDate: DateTime.now(),
      currentProgress: 4,
      zikrId: '1',
    );
    SharedPreferences.setMockInitialValues({
      'goals': [jsonEncode(goal.toJson())],
    });

    final result = await CounterLogic().updateGoalProgress([goal], '2');
    final updated = (result['goals'] as List<Goal>).single;
    expect(updated.currentProgress, 5);
    expect(updated.targetCount, 100);
    expect((await SettingsService().getGoals()).single.currentProgress, 5);
  });

  testWidgets('dhikr picker leaves 2dp on the left and right of the cards',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final theme = AppThemes.getTheme('calm');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZikrSelectionDialog(
            defaultZikrs: DefaultZikrs.zikrs,
            customZikrs: const [],
            selectedZikr: DefaultZikrs.zikrs.first,
            currentLanguage: 'en',
            onZikrSelected: (_) {},
            onEditZikr: (_) {},
            onAddCustomZikr: () {},
            onDeleteZikr: (_) {},
            zikrTargets: const {},
            themeConfig: theme,
            localizations: AppLocalizations('en'),
          ),
        ),
      ),
    );

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(
      dialog.insetPadding,
      const EdgeInsets.symmetric(horizontal: 2, vertical: 24),
    );

    final card = tester.getRect(find.text('Subhanallah'));
    expect(card.left, lessThan(24));
  });

  testWidgets('goals dialog keeps the written daily target visible',
      (tester) async {
    final theme = AppThemes.getTheme('ocean_blue');
    final goal = Goal(
      id: 'daily-1',
      type: 'daily',
      targetCount: 250,
      startDate: DateTime.now(),
      currentProgress: 12,
      zikrId: '1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoalDialog(
            themeConfig: theme,
            localizations: AppLocalizations('en'),
            currentGoals: [goal],
            availableZikrs: DefaultZikrs.zikrs,
            currentLanguage: 'en',
            onGoalSet: (_) {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('goal-written-target')), findsOneWidget);
    expect(find.text('250'), findsWidgets);
    final field = tester.widget<TextField>(find.byKey(const Key('goal-target-field')));
    expect(field.controller?.text, '250');

    await tester.tap(find.text('Weekly Goal'));
    await tester.pump();
    expect(find.byKey(const Key('goal-written-target')), findsNothing);
    expect(
      tester.widget<TextField>(find.byKey(const Key('goal-target-field'))).controller?.text,
      isEmpty,
    );

    await tester.tap(find.text('Daily Goal').last);
    await tester.pump();
    expect(find.text('250'), findsWidgets);
    expect(
      tester.widget<TextField>(find.byKey(const Key('goal-target-field'))).controller?.text,
      '250',
    );
  });

  testWidgets('target-complete dialog uses the theme surface', (tester) async {
    final theme = AppThemes.getThemeForMode('ocean_blue', true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuccessDialog(
            count: 33,
            onContinue: () {},
            onReset: () {},
            themeConfig: theme,
            localizations: AppLocalizations('en'),
          ),
        ),
      ),
    );

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.backgroundColor, Colors.transparent);
    expect(find.text('Target reached!'), findsOneWidget);
  });

  testWidgets('statistics export toast uses the theme background', (tester) async {
    final theme = AppThemes.getThemeForMode('ocean_blue', true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    CalmStyle.snackBar(
                      theme,
                      content: const Text('Statistics saved: statistics.json'),
                    ),
                  );
                },
                child: const Text('Export'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Export'));
    await tester.pump();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.backgroundColor, theme.backgroundColor);
    expect(snackBar.backgroundColor, isNot(Colors.green));
    expect(find.text('Statistics saved: statistics.json'), findsOneWidget);
  });

  test('statistics export source no longer uses a stock green toast', () {
    final source = File('lib/screens/statistics_screen_new.dart').readAsStringSync();
    final start = source.indexOf('Future<void> _exportStatistics()');
    expect(start, greaterThanOrEqualTo(0));
    final end = source.indexOf('String _formatStatsAsJson', start);
    expect(end, greaterThan(start));
    final body = source.substring(start, end);
    expect(body.contains('Colors.green'), isFalse);
    expect(body.contains('CalmStyle.snackBar'), isTrue);
    expect(body.contains('exportDisplayName'), isTrue);
  });
}
