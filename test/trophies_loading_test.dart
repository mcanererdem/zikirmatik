import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/screens/kupa_screen_new.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
      'total_zikrs_user_test': 12,
    });
    await DynamicLocalizationHelper.setLanguage('en');
  });

  testWidgets('trophies screen finishes loading and shows a back button',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KupaScreenNew(
                        themeConfig: AppThemes.getTheme('calm'),
                        localizations: AppLocalizations('en'),
                        currentUserId: 'user_test',
                      ),
                    ),
                  );
                },
                child: const Text('Open trophies'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open trophies'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Trophies'), findsOneWidget);
    expect(find.text('Bronze Cup'), findsOneWidget);
    expect(find.text('Daily Warrior'), findsOneWidget);
    expect(find.text('Reach 1000 dhikr today.'), findsOneWidget);
    expect(find.text('You completed 1000 dhikr today!'), findsNothing);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Open trophies'), findsOneWidget);
  });

  testWidgets('trophies screen unlocks Daily Warrior from today\'s count',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
      'total_zikrs_user_test': 12,
      'daily_count_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}':
          1000,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: KupaScreenNew(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          currentUserId: 'user_test',
        ),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Daily Warrior'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
