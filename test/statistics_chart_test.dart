import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/screens/statistics_screen_new.dart';
import 'package:zikirmatik_app/utils/daily_count_keys.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/utils/weekly_chart_scale.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final today = DateTime.now();
    final todayKey = DailyCountKeys.canonicalKey(
      DateTime(today.year, today.month, today.day),
    );
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
      'total_zikrs_user_test': 4,
      todayKey: 4,
    });
    await DynamicLocalizationHelper.setLanguage('en');
  });

  testWidgets('weekly chart shows seven days and scales bars to the counts',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: StatisticsScreenNew(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          currentUserId: 'user_test',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Weekly Chart'), findsOneWidget);
    for (var i = 0; i < WeeklyChartScale.dayCount; i++) {
      expect(find.byKey(Key('weekly-bar-track-$i')), findsOneWidget);
      expect(find.byKey(Key('weekly-bar-fill-$i')), findsOneWidget);
    }

    final todayFill = tester.widget<FractionallySizedBox>(
      find.byKey(const Key('weekly-bar-fill-6')),
    );
    expect(todayFill.heightFactor, 1);

    for (var i = 0; i < 6; i++) {
      final fill = tester.widget<FractionallySizedBox>(
        find.byKey(Key('weekly-bar-fill-$i')),
      );
      expect(fill.heightFactor, 0);
    }

    expect(find.text('4'), findsWidgets);
    expect(find.text('0'), findsWidgets);
  });
}
